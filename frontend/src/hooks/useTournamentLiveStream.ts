import { useEffect } from "react";
import { useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { API_BASE_URL } from "@/lib/apiClient";

export function useTournamentLiveStream(enabled = true) {
  const queryClient = useQueryClient();

  useEffect(() => {
    if (!enabled || typeof window === "undefined" || typeof EventSource === "undefined") {
      return;
    }

    let source: EventSource | null = null;
    let closed = false;

    const connect = () => {
      if (closed || source) return;
      try {
        source = new EventSource(`${API_BASE_URL}/events/stream`);

        const handleMatchEvent = () => {
          queryClient.invalidateQueries({ queryKey: ["matches"] });
          queryClient.invalidateQueries({ queryKey: ["match"] });
          queryClient.invalidateQueries({ queryKey: ["standings"] });
        };

        const handleAnnouncementPublished = (evt: MessageEvent) => {
          queryClient.invalidateQueries({ queryKey: ["announcements"] });
          try {
            const parsed = JSON.parse(evt.data);
            const ann = parsed?.data;
            if (ann?.type === "important" && ann?.title) {
              toast.info(ann.title, { description: ann.message, duration: 8000 });
            }
          } catch {
            // Ignore malformed SSE payload
          }
        };

        const handleAnnouncementChange = () => {
          queryClient.invalidateQueries({ queryKey: ["announcements"] });
        };

        source.addEventListener("match.updated", handleMatchEvent);
        source.addEventListener("match.completed", handleMatchEvent);
        source.addEventListener("match.deleted", handleMatchEvent);
        source.addEventListener("announcement.published", handleAnnouncementPublished);
        source.addEventListener("announcement.updated", handleAnnouncementChange);
        source.addEventListener("announcement.deleted", handleAnnouncementChange);
      } catch {
        // Fallback polling handled by React Query staleTime/refetchOnWindowFocus
      }
    };

    const disconnect = () => {
      if (source) {
        source.close();
        source = null;
      }
    };

    const onVisibilityChange = () => {
      if (document.visibilityState === "visible") {
        connect();
      } else {
        disconnect();
      }
    };

    if (document.visibilityState === "visible") {
      connect();
    }
    document.addEventListener("visibilitychange", onVisibilityChange);

    return () => {
      closed = true;
      document.removeEventListener("visibilitychange", onVisibilityChange);
      disconnect();
    };
  }, [enabled, queryClient]);
}
