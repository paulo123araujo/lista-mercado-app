.PHONY: setup e2e gen catalogo migracoes run-dev run-prod test analyze format apk-dev apk-prod

setup:
	git config core.hooksPath .githooks

gen:
	dart run build_runner build --delete-conflicting-outputs

migracoes:
	dart run drift_dev make-migrations

catalogo:
	node tool/catalogo/gerar.mjs
	dart format lib/features/lista/domain/catalogo_gerado.dart lib/features/lista/view/aparencia_catalogo_gerado.dart

run-dev:
	flutter run --flavor dev -t lib/main_dev.dart

run-prod:
	flutter run --flavor prod -t lib/main_prod.dart

test:
	flutter test

e2e:
	flutter test integration_test --flavor dev

analyze:
	flutter analyze

format:
	dart format .

apk-dev:
	flutter build apk --flavor dev -t lib/main_dev.dart

apk-prod:
	flutter build apk --flavor prod -t lib/main_prod.dart
