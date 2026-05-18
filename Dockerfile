# Use the official .NET SDK image as a base image
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /app
ARG VERSION=0.0.0
ARG ASSEMBLY_VERSION=0.0.0
ARG FILE_VERSION=0.0.0
ARG INFORMATIONAL_VERSION=0.0.0-local

# Copy the solution file, all project files (*.csproj), and all source code
# We copy everything needed for build and restore in one go
COPY *.slnx ./
COPY CloudflareDnsApi/*.csproj ./CloudflareDnsApi/
COPY CloudflareDnsApi.Tests/*.csproj ./CloudflareDnsApi.Tests/
COPY Directory.Packages.props .
COPY Directory.Build.props .
COPY version.json .

COPY CloudflareDnsApi/. ./CloudflareDnsApi/
COPY CloudflareDnsApi.Tests/. ./CloudflareDnsApi.Tests/

# Build the entire solution
# CI passes NBGV-computed values because .git is intentionally excluded from the Docker context.
RUN dotnet build CloudflareDnsApi.slnx -c Release \
  /p:GenerateAssemblyVersionInfo=false \
  /p:GenerateAssemblyVersionAttribute=true \
  /p:GenerateAssemblyFileVersionAttribute=true \
  /p:GenerateAssemblyInformationalVersionAttribute=true \
  /p:IncludeSourceRevisionInInformationalVersion=false \
  /p:Version=${VERSION} \
  /p:AssemblyVersion=${ASSEMBLY_VERSION} \
  /p:FileVersion=${FILE_VERSION} \
  /p:InformationalVersion=${INFORMATIONAL_VERSION}

# Publish the main application project
# Use --no-build here as the build was already done in the previous step
RUN dotnet publish CloudflareDnsApi/CloudflareDnsApi.csproj -c Release -o out --no-build

# Create a runtime image
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app
ARG APP_BUILD_ID=local
ARG APP_COMMIT=unknown
ENV APP_BUILD_ID=${APP_BUILD_ID}
ENV APP_COMMIT=${APP_COMMIT}
COPY --from=build /app/out ./
ENTRYPOINT ["dotnet", "CloudflareDnsApi.dll"]
