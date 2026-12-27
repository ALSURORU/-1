
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

COPY backend/MuseumApi/MuseumApi.csproj ./backend/MuseumApi/
RUN dotnet restore ./backend/MuseumApi/MuseumApi.csproj

COPY backend/MuseumApi/ ./backend/MuseumApi/
WORKDIR /src/backend/MuseumApi
RUN dotnet publish MuseumApi.csproj -c Release -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
COPY --from=build /app/publish .
ENV ASPNETCORE_URLS=http://+:10000
EXPOSE 10000
ENTRYPOINT ["sh", "-c", "dotnet MuseumApi.dll --urls http://0.0.0.0:${PORT:-10000}"]
