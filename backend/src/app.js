import express from 'express';
import { healthRouter } from './routes/health.js';
import { notFoundHandler, errorHandler } from './middleware/errorHandler.js'; 
export const app = express();

app.use(express.json());

app.use('/health', healthRouter);

app.use(notFoundHandler);
app.use(errorHandler);