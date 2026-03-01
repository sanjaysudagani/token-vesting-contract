.PHONY: fmt lint build test pycheck schedule ci-local clean

fmt:
	forge fmt

lint:
	forge lint

build:
	forge build

test:
	forge test --force -vv

pycheck:
	python3 -m py_compile scripts/*.py

schedule:
	mkdir -p output
	python3 scripts/vesting_schedule.py \
		--total-allocation 1000000000000000000000 \
		--start-date 2026-03-01 \
		--duration-days 365 \
		--interval-days 30 \
		--output output/sample-vesting-schedule.csv

ci-local:
	forge fmt --check
	forge lint
	forge build
	forge test --force -vv
	python3 -m py_compile scripts/*.py
	$(MAKE) schedule

clean:
	rm -rf cache out broadcast output __pycache__ scripts/__pycache__
