include .envrc

.PHONY: db/psql
db/psql:
	@psql ${university_DB_DSN}