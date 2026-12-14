# Shopfront

Shopfront is a multi-tenant Software-as-a-Service (SaaS) platform targeted at providing clients a method for directly, quickly, and seamlessly deploying and integrating e-commerce shops (eShops) into their websites.

This is a **portfolio project** designed to simulate real-world expectations. AI assistance was used in some cases to save time, but was thoroughly reviewed.

[![Docker Build and Publish](https://github.com/tyqualters/shopfront/actions/workflows/docker.yml/badge.svg)](https://github.com/tyqualters/shopfront/actions/workflows/docker.yml)

Check it out here: <https://vender.typrograms.com>

## Documentation

Documentation is written in Markdown and can be compiled with [mdBook](https://github.com/rust-lang/mdBook).

Live documentation at [GitHub.io](https://tyqualters.github.io/shopfront-docs).

## Tech Stack

Backend:

- C++23
- CMake
- Drogon + deps
- MySQL (MariaDB)
- Redis
- Podman / Docker
- Podman-Compose / Docker-Compose
- Bash (Automation)
- GitHub Actions (CI/CD to AWS EC2)

Frontend: <https://github.com/tyqualters/shopfront-react>

## Threat Modeling

Threat model: see [threat-model.md](https://github.com/tyqualters/shopfront/blob/master/threat-model.md)

## Version Tracking

Changes: see [CHANGELOG.md](https://github.com/tyqualters/shopfront/blob/master/CHANGELOG.md).

## Bug Tracking

To report bugs in [GitHub Issues](https://github.com/tyqualters/shopfront/issues).

## Ideas and Milestones

1. Create [Drogon](https://github.com/drogonframework/drogon) Project **(COMPLETED VERSION 0.0.1)**
2. Set up user authentication (very basic) **(COMPLETED VERSION 0.0.1)**
3. Build endpoint routes **(MARKED COMPLETED VERSION 0.0.1)**
4. Build the [frontend (React)](https://github.com/tyqualters/shopfront-react) **(MARKED COMPLETED VERSION 0.0.1)**
5. Build in Shop multi-tenancy **(MARKED COMPLETED VERSION 0.0.1)**
6. Add documentation with [mdBook](https://github.com/rust-lang/mdBook) **(MARKED COMPLETED VERSION 0.0.1)**
7. Add [Google Test (gtest)](https://github.com/google/googletest) and create unit and integration tests
8. Security Pipeline **(MARKED COMPLETED VERSION 0.0.1)**
9. CD for AWS **(MARKED COMPLETED VERSION 0.0.1)**
