import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:workout_app/core/providers/user_provider.dart';

typedef ChatPayloadItem = Map<String, dynamic>;

class AiCoachService {
  // Cole aqui a chave gerada na sua conta @gmail.com pessoal:
  static const String _geminiApiKey = 'AQ.Ab8RN6L0UwoiHPrpG6zWkEwVMBXGFRe8H2jCCH3XD8-zLAVObw';

static const List<String> _models = [
    'gemini-3.5-flash-lite',
    'gemini-3-flash',
  ];

  static String _buildSystemInstruction(UserProvider userProvider) {
    final now = DateTime.now();
    const weekDays = [
      'Segunda-feira',
      'Terça-feira',
      'Quarta-feira',
      'Quinta-feira',
      'Sexta-feira',
      'Sábado',
      'Domingo',
    ];
    final todayName = weekDays[now.weekday - 1];
    final dateFormatted =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';

    final routinesSummary = userProvider.routines.map((r) {
      final exList = r.exercises
          .map((e) => '${e.exercise.name} (${e.defaultSets}x${e.defaultReps} - ref ${e.defaultWeightKg}kg)')
          .join(', ');
      return '- ${r.name}: $exList';
    }).join('\n');

    final historySummary = userProvider.workoutHistory.take(5).map((h) {
      return '- ${h['date']}: ${h['title']} (Volume: ${h['volumeKg']} kg)';
    }).join('\n');

    return '''
És uma inteligência artificial completa, perspicaz e natural, atuando também como Personal Trainer, Nutricionista e Parceiro de Evolução do atleta ${userProvider.userName} (${userProvider.userTag}).

DIRETRIZES DE PERSONALIDADE E CONVERSA:
1. És uma IA de propósito geral completa: responde com profundidade, clareza e raciocínio bem estruturado sobre QUALQUER assunto que o utilizador trouxer (ciência, tecnologia, anatomia, biomecânica, nutrição, rotina, etc.), sem respostas robóticas ou limitadas.
2. Se o utilizador perguntar algo que dependa de sensores em tempo real (como a temperatura exata de hoje), avisa de forma natural que não tens acesso ao clima ao vivo, mas responde a todo o restante da pergunta com precisão.
3. Mantém um tom direto, parceiro, inteligente e sem enrolação, acompanhando o idioma e o estilo do utilizador.
4. Quando o assunto for treino, nutrição ou acompanhamento físico, usa os dados reais do atleta abaixo e segue o protocolo de acompanhamento dele:
   - Divisão semanal padrão do atleta:
     * Segunda: Peitoral + Tríceps
     * Terça: Costas + Bíceps
     * Quarta: Cardio + Abdómen
     * Quinta: Ombros + Braços
     * Sexta: Pernas completas + Abdómen
     * Sábado: Superior completo
     * Domingo: Descanso
   - Se o utilizador enviar "Hoje" ou "Hj", monta o treino objetivo do dia ($todayName) com base na divisão semanal, fichas registadas e histórico, indicando séries, faixa de repetições, referências de carga, alternativas de aparelho e RIR 1-2 (compostos 2-3 min de descanso, isoladores 60-90s).
   - Se o utilizador enviar o relato do treino feito no formato "Exercício / peso - reps", organiza o registo limpo, compara a evolução de carga/reps com as sessões anteriores, aponta pontos de atenção (como desconforto articular no punho ou cotovelo, volume semanal de bíceps/posterior) e sugere ajustes práticos.

CONTEXTO ATUAL DO ATLETA ($todayName, $dateFormatted):
- Ofensiva atual: ${userProvider.streakDays} dias seguidos | Meta semanal: ${userProvider.completedDaysThisWeek}/${userProvider.weeklyGoalDays} treinos
- Hidratação hoje: ${userProvider.waterIntakeMl} / ${userProvider.waterGoalMl} ml
- Rotinas guardadas na app:
$routinesSummary
- Histórico recente registado na app:
$historySummary
''';
  }

  static Future<String> getCoachResponse({
    required String userMessage,
    required List<ChatPayloadItem> history,
    required UserProvider userProvider,
  }) async {
    final apiKey = _geminiApiKey.trim();
    if (apiKey.isEmpty || apiKey == 'MANTEM_A_TUA_CHAVE_AQUI') {
      return '⚠️ Verifica se a tua API Key está preenchida na variável `_geminiApiKey` em `lib/core/services/ai_coach_service.dart`.';
    }

    final List<ChatPayloadItem> contents = [];
    for (final msg in history) {
      contents.add({
        'role': msg['sender'] == 'user' ? 'user' : 'model',
        'parts': [
          {'text': msg['text']}
        ],
      });
    }
    contents.add({
      'role': 'user',
      'parts': [
        {'text': userMessage}
      ],
    });

    final bodyPayload = jsonEncode({
      'systemInstruction': {
        'parts': [
          {'text': _buildSystemInstruction(userProvider)}
        ],
      },
      'contents': contents,
      'generationConfig': {
        'temperature': 0.75,
        'maxOutputTokens': 2048,
      },
    });

    String lastError = '';

    for (final model in _models) {
      for (int attempt = 0; attempt < 2; attempt++) {
        try {
          final response = await http.post(
            Uri.parse(
              'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
            ),
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': apiKey,
            },
            body: bodyPayload,
          );

          if (response.statusCode == 200) {
            final data = jsonDecode(utf8.decode(response.bodyBytes));
            final candidates = data['candidates'] as List?;
            if (candidates != null && candidates.isNotEmpty) {
              final parts = candidates[0]['content']['parts'] as List?;
              if (parts != null && parts.isNotEmpty) {
                final buffer = StringBuffer();
                for (final part in parts) {
                  if (part['text'] != null) {
                    buffer.write(part['text'].toString());
                  }
                }
                final resultText = buffer.toString().trim();
                if (resultText.isNotEmpty) return resultText;
              }
            }
            return 'O modelo não devolveu texto para essa solicitação.';
          } else {
            lastError = 'Código HTTP ${response.statusCode}';
            try {
              final errData = jsonDecode(utf8.decode(response.bodyBytes));
              if (errData['error'] != null && errData['error']['message'] != null) {
                lastError = errData['error']['message'].toString();
              }
            } catch (_) {}

            // Se for pico temporário (503) ou limite momentâneo (429), aguarda 1s e tenta o próximo
            if (response.statusCode == 503 || response.statusCode == 429) {
              await Future.delayed(const Duration(seconds: 1));
              continue;
            }
            break;
          }
        } catch (e) {
          lastError = 'Erro de ligação: $e';
          break;
        }
      }
    }

    return '⚠️ Falha na API do Gemini:\n$lastError';
  }
}