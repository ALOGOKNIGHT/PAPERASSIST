// Public API address only; never add teacher credentials or backend secrets here.
// Local development uses port 8001; the deployed site uses its separate API project.
const isLocalPaperCraft = ['localhost', '127.0.0.1'].includes(window.location.hostname);
window.PAPERCRAFT_API_BASE = isLocalPaperCraft
  ? 'http://127.0.0.1:8001'
  : 'https://paperassist-server.vercel.app';
