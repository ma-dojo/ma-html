# Publiserer den statiske siden i html/ via IPFS til IPNS-nøkkelen "ma".
#
#   make publish   - legg html/ rekursivt til i IPFS, pek IPNS-nøkkelen dit
#                    og flytt den lokale pin-en fra forrige publisering
#   make add       - legg html/ rekursivt til i IPFS (pinnes) uten å publisere
#
# Rot-CID-en fra forrige publisering lagres i .published-cid, slik at den
# gamle pin-en kan fjernes etter at den nye er publisert.
#
# IPFS-daemonen må kjøre for at `ipfs name publish` skal virke.

IPFS     ?= ipfs
IPFS_KEY ?= ma
SRC      ?= html
CID_OPTS ?= --cid-version=1 --pin=true
STATE    ?= .published-cid

.DEFAULT_GOAL := publish
.PHONY: add publish

add:
	$(IPFS) add -Qr $(CID_OPTS) $(SRC)

publish:
	@set -e; \
	old=$$(cat $(STATE) 2>/dev/null || true); \
	cid=$$($(IPFS) add -Qr $(CID_OPTS) $(SRC)); \
	echo "La til $(SRC) som $$cid"; \
	echo "Publiserer $$cid til IPNS-nøkkelen '$(IPFS_KEY)'"; \
	$(IPFS) name publish --key=$(IPFS_KEY) "/ipfs/$$cid"; \
	if [ -n "$$old" ] && [ "$$old" != "$$cid" ]; then \
		echo "Fjerner gammel pin: $$old"; \
		$(IPFS) pin rm "$$old" || echo "Advarsel: klarte ikke å fjerne pin $$old"; \
	fi; \
	echo "$$cid" > $(STATE); \
	echo "Aktiv pin: $$cid (lagret i $(STATE))"
