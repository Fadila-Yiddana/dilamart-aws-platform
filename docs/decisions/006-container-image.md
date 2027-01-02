# 006: Container image and registry

Status: accepted

What: the app is packed as a Docker image from python:3.12-slim, run as a non-root user, and stored in a private ECR repository with immutable tags and scan on push. The first release is tagged v1.

Why: the same image runs on a laptop, in tests and later on ECS, so only settings change. Immutable tags mean a version always points to the same image, which makes rollback safe.

Trade-offs: Docker Desktop needs memory on the laptop, so its memory is capped. The test database is a throwaway container, not RDS. The scan shows known problems but does not prove the image is secure.
