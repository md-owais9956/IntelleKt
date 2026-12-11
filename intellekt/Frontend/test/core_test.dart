import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intellekt/core/config/app_config.dart';
import 'package:intellekt/core/errors/app_exception.dart';
import 'package:intellekt/core/network/api_error_mapper.dart';
import 'package:intellekt/core/utils/formatters.dart';
import 'package:intellekt/core/utils/validators.dart';
import 'package:intellekt/shared/widgets/math_text.dart';

DioException _bad(int status, Object? data) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
        requestOptions: options, statusCode: status, data: data),
  );
}

void main() {
  group('ApiErrorMapper', () {
    test('401 with FastAPI detail keeps the server message', () {
      final e = ApiErrorMapper.map(
          _bad(401, {'detail': 'Incorrect email or password'}));
      expect(e, isA<UnauthorizedException>());
      expect(e.message, 'Incorrect email or password');
    });

    test('"Not authenticated" becomes a session-expired message', () {
      final e = ApiErrorMapper.map(_bad(401, {'detail': 'Not authenticated'}));
      expect(e, isA<UnauthorizedException>());
      expect(e.message, contains('session'));
    });

    test('400 Email already registered', () {
      final e =
          ApiErrorMapper.map(_bad(400, {'detail': 'Email already registered'}));
      expect(e, isA<BadRequestException>());
      expect(e.message, 'Email already registered');
    });

    test('404 detail', () {
      final e = ApiErrorMapper.map(
          _bad(404, {'detail': 'No questions available for this topic'}));
      expect(e, isA<NotFoundException>());
    });

    test('422 Pydantic errors map to fields', () {
      final e = ApiErrorMapper.map(_bad(422, {
        'detail': [
          {
            'loc': ['body', 'password'],
            'msg': 'String should have at least 8 characters',
            'type': 'string_too_short',
          }
        ]
      }));
      expect(e, isA<ValidationException>());
      final v = e as ValidationException;
      expect(v.fieldErrors.keys, contains('password'));
    });

    test('5xx is a server error', () {
      expect(ApiErrorMapper.map(_bad(500, 'Internal Server Error')),
          isA<ServerException>());
    });

    test('connection error is a network error', () {
      final e = ApiErrorMapper.map(DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.connectionError,
      ));
      expect(e, isA<NetworkException>());
      expect(e.isRetryable, isTrue);
    });

    test('timeouts', () {
      final e = ApiErrorMapper.map(DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.receiveTimeout,
      ));
      expect(e, isA<RequestTimeoutException>());
    });
  });

  group('Validators mirror backend rules', () {
    test('password needs 8+ characters', () {
      expect(Validators.newPassword('short'), isNotNull);
      expect(Validators.newPassword('longenough'), isNull);
    });

    test('name needs 2+ characters', () {
      expect(Validators.fullName('A'), isNotNull);
      expect(Validators.fullName('Al'), isNull);
    });

    test('email format', () {
      expect(Validators.email('nope'), isNotNull);
      expect(Validators.email('student@vitbhopal.ac.in'), isNull);
    });

    test('confirm password', () {
      final v = Validators.confirmPassword(() => 'abcdefgh');
      expect(v('abcdefgh'), isNull);
      expect(v('abcdefgx'), isNotNull);
    });
  });

  group('AppConfig', () {
    test('normalises and validates base URLs', () {
      expect(AppConfig.normaliseBaseUrl(' http://10.0.2.2:8000/ '),
          'http://10.0.2.2:8000');
      expect(AppConfig.isValidBaseUrl('https://abc.ngrok-free.app'), isTrue);
      expect(AppConfig.isValidBaseUrl('10.0.2.2:8000'), isFalse);
    });
  });

  group('Formatters', () {
    test('initials and first name', () {
      expect(Formatters.initials('Ada Lovelace'), 'AL');
      expect(Formatters.initials('Ada'), 'A');
      expect(Formatters.initials(''), '?');
      expect(Formatters.firstName('Samaira Quadry'), 'Samaira');
    });

    test('percent', () {
      expect(Formatters.percent(100.0), '100%');
      expect(Formatters.percent(66.67), '66.7%');
    });

    test('greeting by hour', () {
      expect(Formatters.greeting(DateTime(2026, 1, 1, 9)), 'Good morning');
      expect(Formatters.greeting(DateTime(2026, 1, 1, 14)), 'Good afternoon');
      expect(Formatters.greeting(DateTime(2026, 1, 1, 20)), 'Good evening');
    });
  });

  group('MathParser', () {
    test('plain text has no maths', () {
      expect(MathParser.containsMath('P(A|B) = 0.4'), isFalse);
    });

    test('splits inline and display maths', () {
      final segs = MathParser.parse(r'Find $x^2$ then $$\int_0^1 x\,dx$$ done');
      expect(segs, const [
        MathSegment.text('Find '),
        MathSegment.inline('x^2'),
        MathSegment.text(' then '),
        MathSegment.display(r'\int_0^1 x\,dx'),
        MathSegment.text(' done'),
      ]);
    });

    test(r'escaped \$ is literal', () {
      final segs = MathParser.parse(r'Costs \$5 and $y$');
      expect(segs.first, const MathSegment.text(r'Costs $5 and '));
      expect(segs.last, const MathSegment.inline('y'));
    });
  });
}
