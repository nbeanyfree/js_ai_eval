# Build and run the test suite in a clean, non-interactive CI-style environment
FROM node:20-alpine

WORKDIR /app

# Install dependencies from package.json
COPY package.json ./
RUN npm install

# Copy application and test source
COPY . .

# Run tests by default
CMD ["npm", "test"]
