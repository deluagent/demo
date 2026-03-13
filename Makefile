.PHONY: demo services stop install

install:
	npm install

demo: install
	node run.js

services:
	@echo "Starting all services..."
	@(cd ../service-registry-api && PORT=3457 node index.js &) && echo "  ✓ service-registry-api → :3457"
	@(cd ../reputation-oracle && node index.js &)   && echo "  ✓ reputation-oracle    → :4003"
	@(cd ../venice-proxy && node index.js &)        && echo "  ✓ venice-proxy         → :4010"
	@(cd ../price-oracle && node index.js &)        && echo "  ✓ price-oracle         → :4020"
	@echo "Services started. Run 'make demo' to run the demo."

stop:
	@pkill -f "node index.js" || true
	@echo "Services stopped."
