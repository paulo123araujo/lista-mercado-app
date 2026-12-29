.PHONY: gen run-dev run-prod test analyze format apk-dev apk-prod

gen:
	dart run build_runner build --delete-conflicting-outputs

run-dev:
	flutter run --flavor dev -t lib/main_dev.dart

run-prod:
	flutter run --flavor prod -t lib/main_prod.dart

test:
	flutter test

analyze:
	flutter analyze

format:
	dart format .

apk-dev:
	flutter build apk --flavor dev -t lib/main_dev.dart

apk-prod:
	flutter build apk --flavor prod -t lib/main_prod.dart
