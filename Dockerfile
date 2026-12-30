# syntax=docker/dockerfile:1
# Gera o blog e serve os arquivos estáticos, junto com o mapa State of the Art e o Observatório.
# Os dois vêm prontos da main dos seus repositórios: cada publicação deste serviço pega a versão mais nova.
# O build.py check falha a imagem se algum post estiver quebrado, então nada errado vai ao ar.
FROM python:3.13-alpine AS build
WORKDIR /src
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
RUN python build.py check && python build.py

FROM nginx:1.30-alpine-slim
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/public/ /usr/share/nginx/html/
ADD https://github.com/eduardoworrel/state-of-the-art-webai.git#main:docs /usr/share/nginx/html/state-of-the-art/
ADD https://github.com/eduardoworrel/observatorio-webai.git#main:web /usr/share/nginx/html/observatorio/
EXPOSE 8080
