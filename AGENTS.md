# AGENTS.md

## Project Shape
- .NET 10 solution file is `CloudflareDnsApi.slnx`; install/use a .NET 10 SDK (`dotnet --version` currently reports `10.0.300`).
- Main API project is `CloudflareDnsApi/CloudflareDnsApi.csproj`; tests live in `CloudflareDnsApi.Tests/CloudflareDnsApi.Tests.csproj`.
- Package versions are centrally managed in `Directory.Packages.props`; keep `PackageReference` versions out of individual `.csproj` files.

## Commands
- Restore/build/test like CI: `dotnet restore`, then `dotnet build --configuration Release --no-restore`, then `dotnet test --configuration Release --no-build --verbosity normal`.
- Fast local verification: `dotnet test --configuration Release`.
- Run one test by filter, for example: `dotnet test CloudflareDnsApi.Tests/CloudflareDnsApi.Tests.csproj --filter FullyQualifiedName~CloudflareApiResponseTests.CanDeserializeCloudflareListDnsRecordsResponse`.
- Run the API: `dotnet run --project CloudflareDnsApi/CloudflareDnsApi.csproj`; local launch profiles use `http://localhost:5064` and `https://localhost:7064`.
- Build the container with the repo-root Dockerfile: `docker build -t cloudflare-dns-api .`.

## Runtime Gotchas
- App startup resolves `CloudflareService` before `app.Run()`, so `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ZONE_ID` must be set for the API to start, even if only opening Swagger.
- `launchSettings.json` contains placeholder Cloudflare values; replace them with real env vars for manual endpoint testing.
- Root `/` redirects to `/swagger`; API endpoints are `POST /api/dns` and `GET /api/dns/{name}`.

## Implementation Notes
- Endpoint wiring is in `CloudflareDnsApi/Program.cs`; Cloudflare HTTP calls and env loading are in `Services/CloudflareService.cs`.
- JSON behavior is centralized in `JsonUtils.ConfigureOptions()` and includes case-insensitive properties plus string enum conversion; use it for Cloudflare response/request serialization paths.
- Although `DnsRecordType` includes `AAAA`, `POST /api/dns` currently accepts only `A` and `CNAME`; do not assume all enum values are API-supported.
- Version display uses `VersionUtils`: local/dev reads `version.json`, while Production reads assembly informational version. CI uses Nerdbank.GitVersioning plus `dotnet-setversion` before build.

## CI / Release
- GitHub Actions builds on every branch push and PR to `main` using .NET SDK `10.0`, then runs Release tests before Docker buildx.
- GHCR image tags differ by branch: `main` gets normal semver and `latest`; non-main refs get `rc-` prefixed tags.
