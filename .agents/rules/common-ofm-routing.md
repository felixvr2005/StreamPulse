# OFM Gateway Routing and Privacy Rules

## Purpose

Defines policies for delegating tasks to the local OFM (Our Free Model) gateway on `http://127.0.0.1:18900/v1` to minimize token consumption while strictly protecting sensitive data.

## Security Constraints (CRITICAL)

- NEVER send secrets, private keys, API keys, passwords, or tokens to OFM free tier models.
- NEVER send `.env`, `.env.local`, or configuration files containing credentials.
- NEVER send proprietary core business logic, proprietary algorithms, or user PII.
- High-security tasks (auth, payments, sensitive database logic) MUST remain on the primary ECC agent.

## Allowed Delegation

- Low-risk code formatting, linting, and comment generation.
- Public documentation questions and library syntax examples.
- Unit test skeleton generation with mock fixtures.
- Boilerplate generation (DTOs, interface templates, value objects).

## Gateway Target

- Default target: `combo:ecc-free-tier` (resilient fallback chain across validated free inference lanes).
- Local credentials: stored in `services/our-free-model/.env.local` (`0600` permissions).
