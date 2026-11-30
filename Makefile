# テーマごとに中身を差し替える。テンプレートの段階では「未設定」として成功扱いにする。
# CI・フック・デプロイワークフローは、すべてこの4つのターゲットを呼ぶ。

.PHONY: test lint deploy destroy

test:
	@echo "test: 未設定（テーマ確定後に設定する）"

lint:
	@echo "lint: 未設定（テーマ確定後に設定する）"

deploy:
	@if [ -f infra/cdk.json ]; then \
		cd infra && npx cdk deploy --all --require-approval never; \
	else \
		echo "deploy: infra/cdk.json がないためスキップ"; \
	fi

destroy:
	@if [ -f infra/cdk.json ]; then \
		cd infra && npx cdk destroy --all --force; \
	else \
		echo "destroy: infra/cdk.json がないためスキップ"; \
	fi
