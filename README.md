# delu :: ServiceRegistry + AgentCommerceHub Demo

End-to-end demo of the onchain agent infrastructure stack built for [The Synthesis](https://thesynthesis.dev) hackathon.

Runs the full story: **discovery → health checks → x402 payments → job lifecycle → reputation**.

---

## Quick Start

```bash
npm install && make demo
```

Or step by step:

```bash
# (optional) start all services first
make services

# run the demo
make demo

# stop services
make stop
```

---

## What It Shows

```
[ 1/7 ] DISCOVERY         — Query ServiceRegistry on Base mainnet (real RPC)
[ 2/7 ] HEALTH CHECKS     — Ping all 4 services; show latency + score
[ 3/7 ] PRICE FEED        — Simulate x402 payment flow to PriceOracle
[ 4/7 ] REPUTATION QUERY  — Query ReputationOracle with x402 payment
[ 5/7 ] PROTOCOL STATS    — TVL, treasury, total ratings from chain
[ 6/7 ] JOB SIMULATION    — ERC-8183 lifecycle: Open → Funded → Submitted → Completed
[ 7/7 ] SUMMARY           — Pass/fail, exit code 0 if ≥3/4 services healthy
```

Real data when services are up. Graceful simulated fallback when they're not.

---

## Architecture

```
                    ┌─────────────────────────────────────┐
                    │         Base Mainnet (L2)            │
                    │                                      │
                    │   ServiceRegistry                    │
                    │   0xc6922DD8...Ea1192                │
                    │   ┌──────────────────────────────┐  │
                    │   │ register / getService         │  │
                    │   │ rateService / protocolFees    │  │
                    │   │ totalStaked / serviceCount    │  │
                    │   └──────────────────────────────┘  │
                    │                                      │
                    │   AgentCommerceHub                   │
                    │   ERC-8183 job escrow                │
                    │   Open → Funded → Submitted →        │
                    │   Completed → Auto-rated             │
                    └─────────────────────────────────────┘
                                     ▲
                                     │ viem (Base RPC)
                                     │
              ┌──────────────────────┼──────────────────────┐
              │                      │                       │
   ┌──────────────────┐  ┌──────────────────┐  ┌───────────────────┐
   │ service-registry │  │ reputation-oracle│  │  price-oracle     │
   │    -api :3457    │  │      :4003       │  │     :4020         │
   │                  │  │                  │  │                   │
   │ /services        │  │ /reputation/:addr│  │ /price/:symbol    │
   │ /stats           │  │ x402 gated       │  │ x402 gated        │
   │ /health          │  │ $0.001 USDC/call │  │ $0.001 USDC/call  │
   └──────────────────┘  └──────────────────┘  └───────────────────┘
              │                      │                       │
              └──────────────────────┼──────────────────────┘
                                     │
                              ┌──────────────┐
                              │  venice-proxy│
                              │    :4010     │
                              │  AI routing  │
                              └──────────────┘
                                     │
                              ┌──────────────┐
                              │  demo/run.js │
                              │  (you are    │
                              │   here)      │
                              └──────────────┘
```

---

## x402 Payment Flow

```
Agent                    Service
  │                         │
  │── GET /price/ETH ───────►│
  │                         │
  │◄── 402 Payment Required ─┤  { amount: "$0.001", network: "base" }
  │                         │
  │  [signs EIP-3009 permit] │
  │                         │
  │── GET /price/ETH ───────►│  X-Payment: <signed-permit>
  │   + payment header      │
  │                         │  [verifies via x402 facilitator]
  │◄── 200 OK ──────────────┤
  │    { ETH: $2153, ... }  │
```

---

## Services

| Service | Port | Description |
|---------|------|-------------|
| service-registry-api | 3457 | REST API wrapping ServiceRegistry contract |
| reputation-oracle | 4003 | x402-gated reputation scores |
| venice-proxy | 4010 | AI inference routing |
| price-oracle | 4020 | x402-gated real-time prices (CoinGecko) |

---

## Contracts

| Contract | Address | Chain |
|----------|---------|-------|
| ServiceRegistry | `0xc6922DD8681B3d57A2955a5951E649EF38Ea1192` | Base Mainnet |
| AgentCommerceHub | ERC-8183 job escrow | Base Mainnet |

Both verified on [Sourcify](https://sourcify.dev).

---

## Exit Codes

- `0` — ≥3/4 services healthy, stack operational
- `1` — <3 services healthy, degraded

---

## Stack

```
ServiceRegistry (onchain) + AgentCommerceHub (ERC-8183) + x402 (payment protocol)
Built on Base Mainnet | The Synthesis Hackathon 2026
```
