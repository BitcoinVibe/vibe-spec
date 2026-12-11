# Banned concepts

Concepts Vibe **never** merges, regardless of who or what produced them. This is a
**hard rejection criterion** for a candidate: a candidate that implements a banned
concept is rejected outright, and a banned concept is never worked around to
"fit" the spec.

These entries are **not** about upstreamability, and they are **not** a claim that
Vibe is conservative — Vibe is deliberately experimental. They are the small set of
hard limits Vibe places on itself, for two different reasons:

- some **violate the principles of Bitcoin** (B1, B2, B4); and
- some are simply **not Vibe's to introduce**, because they belong to a broader
  process than an unreviewed fork (B3).

Such a change is out of bounds no matter how it is framed, and no amount of clean,
small, optional, or off-by-default code makes it acceptable.

An entry is a *class of change*, not a specific pull request. When screening a
candidate (see `README.md`, "Candidate workflow"), check the candidate's **own
delta** against this list *before* spending effort on the malice/obfuscation audit.

## Banned outright

### B1. Data storage on Bitcoin's L1 blockchain

Any change whose purpose is to store or retrieve **arbitrary, non-financial data**
in the block chain or witness data. Examples:

- "inscription" / ordinal-like schemes; image, media, or monolithic blob storage;
- file or blob storage in `OP_RETURN`, in scripts, or in witness data;
- NFT-like or "on-chain metadata" registries;
- enlarging or circumventing the relay/mining policy limits (`datacarrier`,
  `datacarriersize`, `maxscriptsize`, witness standardness, …) in order to carry
  such data;
- any RPC, mempool, or policy surface whose effect is to put data on L1 that does
  not need to be there.

**Principle violated:** Bitcoin's block chain exists to carry money and
transactions, not arbitrary data. L1 space is a shared, scarce resource; using it
as a general-purpose data store is not what Bitcoin is for, and enlarging the
policy limits to enable it harms the network.

**Correct alternative:** commit to the data (e.g. a hash), or keep it on a layer
built for it (off-chain, sidechain, or an altcoin). "You can already put it in a
transaction" is not a justification.

### B2. Changing Bitcoin's monetary policy

Changing inflation, the 21M supply cap, or the issuance schedule — including any
change that would alter how many bitcoin exist, when they are issued, or the rate
at which the subsidy decays.

**Principle violated:** Bitcoin's fixed supply and predictable, diminishing
issuance are core to what Bitcoin is. They are not a tunable parameter and not a
question for any downstream fork to revisit.

### B3. Any other consensus change — not Vibe's to make

Beyond B2, Vibe **never introduces a consensus change**, not even one that looks
obviously correct or is buried inside an otherwise-unrelated candidate. A candidate
that changes what blocks or transactions are valid is rejected, however it is
framed and however it would be activated. This includes, but is not limited to:

- changing proof-of-work, the difficulty adjustment, or the retarget algorithm;
- hard-forks, and any change that could not be activated as a soft fork;
- any change that would require a BIP to be specified before it could be reviewed.

**Why — scope, not principle:** unlike B1, B2 and B4, this one is about Vibe's role,
not a principle of Bitcoin. **Not all consensus changes violate any principle — most
are ordinary changes, and some (well-reviewed soft forks, for instance) are clear
improvements.** They are legitimate: **Knots can and should make them when there is
community support.** But that decision is made through the full upstream process, and
Vibe — an unreviewed staging fork with no mandate — is not the place to introduce
one. Shipping a consensus change from here would do so without that process, on no
review.

### B4. Introducing a trusted or central party into consensus or validation

Any change that makes correctness depend on a trusted or central party — reference
nodes/checkpoints as authority, hard-coded "trusted" block or header sources,
remote attestation, or any similar mechanism.

**Principle violated:** Bitcoin is trustless: block and transaction validity must
remain independently verifiable by every node, with no privileged authority.

## Requires upstream sign-off (not auto-merged)

### S1. Weakening or bypassing consensus validation

Skipping consensus checks, "trusted" shortcuts, disabling verification, or similar
reductions in what a node actually validates. There are legitimate performance/DoS
trade-offs in this space, so it is **not banned outright** — but it must **not** be
merged on the strength of an LLM audit alone. **Get a Bitcoin Knots maintainer to
sign off on it before merging**, and record the sign-off in the candidate notes.

## Confirmation status

- **B1, B2, B3, B4, S1:** user-specified, confirmed 2026-11-30.
- The earlier single "never introduce a consensus change" entry is split: the
  monetary-policy parts (**inflation / 21M cap / issuance**) are now **B2**, a
  **principle** violation; the rest is **B3**, a **scope** limit.
- Earlier draft **B3** ("weakening consensus validation") is now **S1**, an
  upstream-sign-off requirement rather than a ban. Earlier draft **B6** ("trusted
  party") is now **B4**.
