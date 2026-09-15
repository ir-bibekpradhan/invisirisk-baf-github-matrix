FROM mcr.microsoft.com/dotnet/sdk:8.0.404-bookworm-slim AS build
WORKDIR /src
COPY fixtures/nuget/ ./
ARG PSE_PROXY
RUN dotnet restore BafFixture.csproj && dotnet publish BafFixture.csproj -c Release -o /out --no-restore

FROM mcr.microsoft.com/dotnet/runtime:8.0.11-bookworm-slim
WORKDIR /app
COPY --from=build /out ./
CMD ["dotnet", "BafFixture.dll"]
