import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { apiRequest } from "@/lib/apiClient";

export interface Announcement {
  id: string;
  title: string;
  message: string;
  type: "info" | "important" | "update";
  is_pinned?: boolean;
  timestamp: string;
}

const DEFAULT_ANNOUNCEMENTS: Announcement[] = [
  {
    id: "default-1",
    title: "Welcome to KSRCT — South Zone Men's Cricket 2026-27",
    message:
      "K.S. Rangasamy College of Technology welcomes all 142 participating universities to the South Zone Men's Cricket Tournament 2026-27.",
    type: "info",
    timestamp: new Date().toISOString(),
  },
];

export const useAnnouncements = () => {
  const queryClient = useQueryClient();

  const query = useQuery({
    queryKey: ["announcements"],
    queryFn: ({ signal }) => apiRequest<Announcement[]>("/announcements?limit=50", { signal }),
    staleTime: 20_000,
  });

  const createMut = useMutation({
    mutationFn: (ann: Omit<Announcement, "id" | "timestamp">) =>
      apiRequest<Announcement>("/announcements", {
        method: "POST",
        body: {
          title: ann.title,
          message: ann.message,
          type: ann.type,
          is_pinned: ann.type === "important",
        },
      }),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["announcements"] });
    },
  });

  const deleteMut = useMutation({
    mutationFn: (id: string) =>
      apiRequest<void>(`/announcements/${id}`, {
        method: "DELETE",
      }),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["announcements"] });
    },
  });

  return {
    announcements: query.data && query.data.length > 0 ? query.data : DEFAULT_ANNOUNCEMENTS,
    isLoading: query.isLoading,
    addAnnouncement: (ann: Omit<Announcement, "id" | "timestamp">) => createMut.mutateAsync(ann),
    deleteAnnouncement: (id: string) => deleteMut.mutateAsync(id),
  };
};
