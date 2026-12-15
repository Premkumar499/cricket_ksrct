import { createRoot } from "react-dom/client";
import App from "./App.tsx";
import "./index.css";

// Automatically reload if a lazy-loaded chunk fails after a new deployment/rebuild
window.addEventListener("vite:preloadError", () => {
  window.location.reload();
});

createRoot(document.getElementById("root")!).render(<App />);
