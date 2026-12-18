# Keep the Prisma CLI in the migration image, separate from the API process.
FROM node:22.22.3-alpine3.23@sha256:968df39aedcea65eeb078fb336ed7191baf48f972b4479711397108be0966920 AS base
RUN apk upgrade --no-cache \
    && apk add --no-cache openssl
WORKDIR /app

FROM base AS build
COPY package.json package-lock.json ./
COPY prisma ./prisma
RUN npm ci
COPY . .
RUN ./node_modules/.bin/prisma generate && npm run build

FROM build AS test
CMD ["npm", "test", "--", "--runInBand"]

FROM build AS production
RUN npm prune --omit=dev

FROM production AS api-dependencies
# The generated client has its own native query engine. Only migration uses the CLI engines.
RUN rm -rf node_modules/prisma node_modules/.bin/prisma node_modules/@prisma/engines \
    && node -e "require('@prisma/client'); require('bcrypt')"

FROM base AS migration
ENV NODE_ENV=production
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/corepack \
      /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/yarn /usr/local/bin/yarnpkg /usr/local/bin/corepack
RUN apk add --no-cache postgresql17-client
COPY --from=production /app/node_modules ./node_modules
COPY prisma/schema.prisma ./prisma/
COPY prisma/migrations ./prisma/migrations
COPY --from=build /app/dist/src/modules/fhir/outbox.util.js /app/dist/src/database/constants.js ./
COPY docker/migrate.sh docker/seed-local.cjs docker/grant-runtime.sql ./
USER node
CMD ["sh", "./migrate.sh"]

FROM base AS backend
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/corepack \
      /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/yarn /usr/local/bin/yarnpkg /usr/local/bin/corepack
ENV NODE_ENV=production PORT=3000
COPY --from=api-dependencies /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY docker/runtime-env.sh ./
USER node
EXPOSE 3000
HEALTHCHECK --interval=10s --timeout=8s --start-period=15s --retries=6 \
  CMD node -e "fetch('http://127.0.0.1:3000/v1/health/ready').then(r=>{if(!r.ok)process.exit(1)}).catch(()=>process.exit(1))"
ENTRYPOINT ["sh", "./runtime-env.sh"]
CMD ["node", "dist/src/main"]
