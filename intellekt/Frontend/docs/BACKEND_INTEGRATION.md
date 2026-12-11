# IntelleKt — Backend Integration Notes

Source of truth: `IntelleKt_backend_V1.ipynb` (FastAPI + SQLAlchemy + SQLite).
Every route the app calls is listed in `lib/core/network/api_endpoints.dart`.

## 1. Endpoints used by the app

| Method | Route | Auth | Used by | Response (from notebook output) |
|---|---|---|---|---|
| GET | `/health` | – | Settings → Backend server → Test | `{status, database}` |
| POST | `/auth/register` | – | Register screen | `{message, student_id, full_name}` · 400 `Email already registered` · 422 validation |
| POST | `/auth/login` | – | Login screen (and right after register) | `{message, access_token, token_type, student_id}` · 401 `Incorrect email or password` |
| POST | `/auth/logout` | Bearer | Profile → Log out | `{message}` |
| GET | `/subjects` | Bearer | Explore, Dashboard, Assistant context picker | `[{id, name, description}]` |
| GET | `/subjects/{id}/topics` | Bearer | Subject detail, Topic screen, search | `[{id, name, description, difficulty}]` · 404 |
| GET | `/topics/{id}/questions` | Bearer | Quiz screen | `[{id, question, options:{A,B,C,D}, difficulty}]` · 404 |
| POST | `/quizzes/submit` | Bearer | Quiz submit | `{message, student_id, topic, total_questions, correct_answers, score, xp_earned, total_xp, level, topic_attempts, best_topic_score}` |
| GET | `/student/dashboard` | Bearer | Dashboard, Progress, session restore, student name | `{student, total_xp, level, total_quiz_attempts, total_questions_answered, correct_answers, overall_accuracy}` |
| GET | `/student/progress` | Bearer | Progress → Topic performance | `[{topic, attempts, correct_answers, best_score}]` |
| GET | `/student/recommendations` | Bearer | Dashboard, Recommendations | `[{topic, recommendation, reason}]` |
| GET | `/gamification/levels` | Bearer | Level card (Dashboard, Progress, Profile) | `{current_xp, current_level, levels:[{name, xp_required}]}` |

Auth: opaque token from `/auth/login`, sent as `Authorization: Bearer <token>`.
Sessions last 7 days server-side. Any 401 on a protected route signs the
student out and returns them to Login with a "session expired" message.

Quiz answers are sent as `{"topic_id": 1, "answers": {"1": "B", "2": "A"}}`.
JSON keys are strings; Pydantic converts them to the `dict[int, str]` the
backend declares.

## 2. Features in the report but not in the backend

The UI for each is fully built. The integration point is a single class, so
adding the endpoint later means writing one implementation and changing one
provider in `lib/app/providers.dart`. No sample or fake data is shown anywhere.

| Feature (report section) | Missing on backend | Frontend integration point |
|---|---|---|
| AI Mathematics Assistant (3.2–3.4) | No AI / LLM / SymPy route | `AiAssistantService` (`lib/data/services/ai_assistant_service.dart`); currently `PendingAiAssistantService` |
| Topic content: definitions, formulas, theorems, worked examples (3.2 comp. 3) | `topics` table has only name/description/difficulty | `TopicContentService` (`lib/data/services/topic_content_service.dart`) |
| Units (Subject → Unit → Topic) (3.4 C) | No `units` table | Subject screen lists topics directly and shows a notice |
| Per-question quiz feedback and explanations | `/quizzes/submit` returns totals only | Result screen shows your answers and a notice |
| Forgot password | No route | Not shown on Login |
| Profile (`/me`) | No route | Name from `/student/dashboard`; email = address typed at login |
| Learning history / recently visited (3.4 G) | No route | Stored on the device per student, labelled "on this device" |
| Topic lookup by id | No `GET /topics/{id}` | Resolved from `/subjects/{id}/topics` |
| Recommendations/progress → topic link | Rows carry topic **name** only | Matched to curriculum topics by exact name |

### Proposed contracts (for the backend team to accept or change)

These shapes are what the frontend models already parse. They are proposals,
not existing endpoints.

**`POST /assistant/ask`** (Bearer)

```json
// request
{ "message": "Find the Laplace transform of $t e^{2t}$",
  "mode": "hint" | "step_by_step" | "concept",
  "subject_id": 1, "topic_id": 3, "conversation_id": "optional" }

// response
{ "text": "Explanation with inline $maths$ and $$display maths$$",
  "solution": {
    "problem_statement": "Find $\\mathcal{L}\\{t e^{2t}\\}$",
    "steps": [
      { "title": "Transform of t",
        "rule": "$\\mathcal{L}\\{t\\} = \\frac{1}{s^2}$",
        "expression": "\\frac{1}{s^2}",
        "explanation": "Start from the standard transform." }
    ],
    "final_answer": "\\frac{1}{(s-2)^2}"
  },
  "follow_ups": ["Why does the shift apply here?"],
  "conversation_id": "abc",
  "verified": true }
```

**`GET /subjects/{subject_id}/topics/{topic_id}/content`** (Bearer)

```json
{ "definitions": [{ "title": "...", "body": "text with $maths$", "latex": "optional display eq" }],
  "formulas":    [...], "theorems": [...], "examples": [...] }
```

To connect the AI endpoint once it exists:

```dart
class RemoteAiAssistantService implements AiAssistantService {
  RemoteAiAssistantService(this._client);
  final ApiClient _client;
  @override
  bool get isAvailable => true;
  @override
  Future<AssistantReply> ask(AssistantRequest request) async {
    final data = await _client.post('/assistant/ask', body: request.toJson());
    return AssistantReply.fromJson(Json.asMap(data));
  }
}
// lib/app/providers.dart
final aiAssistantServiceProvider = Provider<AiAssistantService>(
  (ref) => RemoteAiAssistantService(ref.watch(apiClientProvider)));
```

## 3. Problems found in the notebook

1. **It will not run from a fresh kernel.** These names are used but never
   defined or imported: `get_db`, `security`, `get_current_student`,
   `hash_password`, `verify_password`, and `timezone`
   (`from datetime import timezone`). The recorded outputs came from cells
   that have since been deleted. The backend owner should restore them.
   `get_current_student` must hash the bearer token with SHA-256, look up
   `AuthSession.token_hash`, reject expired sessions with 401, and return the
   `Student`. Restore the **original** `hash_password` / `verify_password`,
   because a different hashing scheme would lock out existing accounts.
2. **Seed data doesn't match the report's curriculum.** It seeds Probability
   topics under "Engineering Mathematics". The app shows whatever the server
   returns, so adding Laplace Transforms, Fourier Series, and so on is a
   backend data task only.
3. **Reaching the backend from a phone.** The notebook runs in Colab
   (`/content/...`) and installs `pyngrok`. An emulator can only reach
   `10.0.2.2` (your PC), not Colab, so use the ngrok **https** URL in
   Settings → Backend server. The app always sends
   `ngrok-skip-browser-warning: true`, so free ngrok tunnels return JSON
   instead of the HTML warning page.
4. `/gamification/levels` requires auth; one notebook test cell calls it
   without headers and gets 401. This is expected and the app sends the token.
