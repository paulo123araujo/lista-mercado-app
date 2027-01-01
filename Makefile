.PHONY: setup e2e gen catalogo previa icone chave migracoes run-dev run-prod test analyze format apk-dev apk-prod

setup:
	git config core.hooksPath .githooks

gen:
	dart run build_runner build --delete-conflicting-outputs

migracoes:
	dart run drift_dev make-migrations

catalogo:
	node tool/catalogo/gerar.mjs
	dart format lib/features/lista/domain/catalogo_gerado.dart lib/features/lista/view/aparencia_catalogo_gerado.dart

# Prévia de um lote de desenhos: make previa LOTE=<lote> → build/previa/<lote>.png
previa:
	node tool/catalogo/previa.mjs $(LOTE)

icone:
	tool/icone/gerar.sh

# Chave de assinatura do flavor prod (uma vez só; pede a senha)
chave:
	tool/android/criar_chave.sh

run-dev:
	flutter run --flavor dev -t lib/main_dev.dart

run-prod:
	flutter run --flavor prod -t lib/main_prod.dart

test:
	flutter test

# Com mais de um aparelho conectado: make e2e DISPOSITIVO=<serial>
# --no-uninstall: o app dev continua instalado, com seus dados
e2e:
	flutter test integration_test --flavor dev --no-uninstall $(if $(DISPOSITIVO),-d $(DISPOSITIVO))

analyze:
	flutter analyze

format:
	dart format .

apk-dev:
	flutter build apk --flavor dev -t lib/main_dev.dart

apk-prod:
	flutter build apk --flavor prod -t lib/main_prod.dart
