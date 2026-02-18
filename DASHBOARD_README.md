Smart Agriculture Dashboard
==========================

This workspace includes a responsive Agriculture Dashboard built with Next.js (App Router), Tailwind CSS, Recharts, and Lucide-react icons.

Quick start:

```bash
npm install
npm run dev
```

Open http://localhost:3000 to view the dashboard.

Files of interest:
- `src/hooks/useSensorData.js` — mock sensor hook (updates every 5s). Swap for Firebase `onValue` later.
- `src/components/GaugeCard.jsx` — radial gauge cards with color-coded status.
- `src/components/SoilAreaChart.jsx` — smooth area chart for soil moisture trend.
- `src/components/SmartAdvice.jsx` — `generateAdvice()` logic and AI integration placeholder.
- `src/components/DashboardClient.jsx` — main client dashboard.

Notes:
- The `SmartAdvice` component contains a clear placeholder comment where an OpenAI/Gemini API call can be integrated in future.
