# quiver-contracts

On-chain contracts for the Quiver ecosystem, built with [Foundry](https://book.getfoundry.sh/).

## ⚠️ Status: unaudited scaffold

Everything in this repo is a **starting point**, not production-ready code. Before
deploying anywhere real users or real value are involved:

1. Get an independent security audit.
2. Run a public testnet deployment first and let the community poke at it.
3. Consider a bug bounty before mainnet.
4. Have a documented incident/pause plan even for "harmless" registry contracts.

Quiver's core product (the bridge aggregator) deliberately does **not** run its own
bridge contract — cross-chain execution is delegated to already-audited infrastructure
(LayerZero/Stargate, etc). Keep that philosophy here: contracts in this repo should
avoid holding user funds unless there's a very good reason and a completed audit.

## Contents

### `QuiverReferralRegistry.sol`

A minimal, non-custodial referral + points registry:

- Records referrer/referee relationships on-chain (one-time, no overwriting — prevents
  referral hijacking).
- Records point totals, but points are **written by a trusted backend role**
  (`POINTS_WRITER`), not computed on-chain — this contract holds no funds and has no
  minting/transfer authority, so a compromised writer key can't move value, only write
  bogus point numbers (which you can reset by rotating the writer and, if needed,
  deploying a fresh registry).

This is intentionally simple. It's meant as a transparent, auditable log of referral
activity — not a token, not a vault, not a claim mechanism.

## Setup

```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
forge install foundry-rs/forge-std
cp .env.example .env   # fill in RPC URL / deployer key for testnet or mainnet
```

## Test

```bash
forge test -vvv
```

## Deploy

```bash
forge script script/Deploy.s.sol:Deploy \
  --rpc-url $ROBINHOOD_CHAIN_RPC_URL \
  --private-key $DEPLOYER_PRIVATE_KEY \
  --broadcast --verify
```

Always double-check `ROBINHOOD_CHAIN_RPC_URL` against
[docs.robinhood.com/chain/contracts](https://docs.robinhood.com/chain/contracts) before
broadcasting — never trust a hardcoded RPC URL from memory for a mainnet deploy.

## License

MIT
