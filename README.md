# Shopfront

Shopfront is a multi-tenant Software-as-a-Service (SaaS) platform targeted at providing clients a method for directly, quickly, and seamlessly deploying and integrating e-commerce shops (eShops) into their websites.

This is a **portfolio project** designed to simulate real-world expectations. AI assistance was used in some cases to save time, but was thoroughly reviewed.

[![CMake CI Build](https://github.com/tyqualters/shopfront/actions/workflows/cmake-ubuntu.yml/badge.svg)](https://github.com/tyqualters/shopfront/actions/workflows/cmake-ubuntu.yml)

> [!WARNING]
> **Drogon v1.9.14 & OpenSSL 4.1 (`trantor` PR #426 Missing)**
>
> Drogon v1.9.14 does not include upstream `an-tao/trantor` PR #426 for OpenSSL 4.1 compatibility. Building against OpenSSL 4.1 with `-Werror=deprecated-declarations` (or warnings-as-errors) fails in `OpenSSLProvider.cc` on deprecated functions such as `X509_check_host` (and `X509_check_ip_asc`).
>
> **Workarounds:**
>
> - Pull or patch `an-tao/trantor` PR #426, or update to a Drogon/Trantor version containing the fix.
> - Temporarily pass `-Wno-error=deprecated-declarations` (or disable warnings-as-errors) until updated.

## Tech Stack

- C++23
- CMake
- Drogon + deps
- MySQL (MariaDB)
- Redis
- Podman / Docker
- Podman-Compose / Docker-Compose
- Bash (Automation)
- GitHub Actions (CI) (TODO: CD for AWS)

## Ideas and Milestones

1. Create [Drogon](https://github.com/drogonframework/drogon) Project **(COMPLETED VERSION 0.0.1)**
2. Set up user authentication (very basic) **(COMPLETED VERSION 0.0.1)**
3. Build endpoint routes **(MARKED COMPLETED VERSION 0.0.1)**
4. Build the [frontend (React)](https://github.com/tyqualters/shopfront-react) **(IN PROGRESS)**
5. Build in Shop multi-tenancy **(MARKED COMPLETED VERSION 0.0.1)**
6. Add documentation with [mdBook](https://github.com/rust-lang/mdBook)
7. Add [Google Test (gtest)](https://github.com/google/googletest) and create unit and integration tests
8. Fail CI pipeline for security checks **(MARKED COMPLETED VERSION 0.0.1)**
9. CD for AWS (ECS)
10. Multi-user + Multi-role Integration
11. PayPal or Stripe integration

## Threat Modeling

Threat model: see [threat-model.md](https://github.com/tyqualters/shopfront/blob/master/threat-model.md)

## Version Tracking

Changes: see [CHANGELOG.md](https://github.com/tyqualters/shopfront/blob/master/CHANGELOG.md).

## Bug Tracking

To report bugs in [GitHub Issues](https://github.com/tyqualters/shopfront/issues).

## Documentation

Documentation is written in Markdown and can be compiled with [mdBook](https://github.com/rust-lang/mdBook).

Live documentation at [GitHub.io](https://tyqualters.github.io/shopfront-docs).
