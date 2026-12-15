import express from 'express';
import { healthRouter } from './routes/health.js';
export const app = express();

app.use(express.json());

// ขั้น 4: ต่อ route /health ตรงนี้
app.use('/health', healthRouter);
// ขั้น 5: ต่อ middleware 404 + error ตรงนี้ (ต้องอยู่ท้ายสุดเสมอ)