import React, { createContext, useContext } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { apiRequest } from "@/lib/apiClient";
import { useAuth } from "@/context/AuthContext";
import { useTournamentLiveStream } from "@/hooks/useTournamentLiveStream";
import {
  TEAMS,
  VENUES,
  ACCOMMODATION,
  FOOD_SPOTS,
  TRANSPORT,
  CONTACTS,
  GALLERY_IMAGES,
  RULES,
  type Team,
  type Match,
  type PointEntry,
} from "@/data/mockData";
import { MATCHES as STATIC_SCHEDULE_MATCHES } from "@/data/scheduleData";
import type {
  VenueItem,
  AccommodationItem,
  FoodSpotItem,
  TransportItem,
  ContactItem,
  GalleryItem,
  RuleSectionItem,
  TouristPlaceItem,
  QuickLinkItem,
  FeedbackItem,
} from "@/types/api";

export interface ApiMatch extends Match {
  match_number?: number;
  stage?: string | null;
  scheduled_date?: string;
  session?: string;
  session_code?: string;
  overs_per_side?: number;
  venue_id?: string | null;
  team1_id?: string | null;
  team2_id?: string | null;
  team1?: string;
  team2?: string;
  team1_pool?: string | null;
  team2_pool?: string | null;
  team1Score?: string | null;
  team2Score?: string | null;
  winner?: string | null;
  winner_team_id?: string | null;
  result_summary?: string | null;
  version?: number;
}

export interface TournamentInfo {
  total_teams?: number;
  states_represented?: number;
  state_breakdown?: { state: string; count: number }[];
  [key: string]: unknown;
}

interface DataContextType {
  tournament: TournamentInfo | null;
  teams: Team[];
  matches: ApiMatch[];
  pointsTable: PointEntry[];
  venues: VenueItem[];
  accommodation: AccommodationItem[];
  foodSpots: FoodSpotItem[];
  transport: TransportItem[];
  contacts: ContactItem[];
  galleryImages: GalleryItem[];
  rules: string[];
  ruleSections: RuleSectionItem[];
  touristPlaces: TouristPlaceItem[];
  quickLinks: QuickLinkItem[];
  feedback: FeedbackItem[];
  isLoading: boolean;

  // Match mutations
  addMatch: (match: Record<string, unknown>) => Promise<unknown>;
  updateMatch: (match: Record<string, unknown>) => Promise<{ version?: number }>;
  updateMatchScore: (matchId: string, payload: Record<string, unknown>) => Promise<{ advanced_downstream_matches?: unknown[] }>;
  deleteMatch: (id: string) => Promise<void>;

  // Team mutations
  createTeam: (payload: Record<string, unknown>) => Promise<unknown>;
  updateTeam: (id: string, payload: Record<string, unknown>) => Promise<unknown>;
  deleteTeam: (id: string) => Promise<void>;

  // Venue mutations
  createVenue: (payload: Record<string, unknown>) => Promise<{ id: string }>;
  updateVenue: (id: string, payload: Record<string, unknown>) => Promise<unknown>;
  uploadVenuePhoto: (id: string, file: File) => Promise<unknown>;
  deleteVenue: (id: string) => Promise<void>;

  // Gallery mutations
  uploadGalleryPhoto: (file: File, caption: string, category?: string) => Promise<unknown>;
  deleteGalleryPhoto: (id: string) => Promise<void>;

  // Logistics & Content mutations
  saveAccommodation: (payload: Record<string, unknown>, id?: string) => Promise<unknown>;
  deleteAccommodation: (id: string) => Promise<void>;
  saveFoodSpot: (payload: Record<string, unknown>, id?: string) => Promise<unknown>;
  deleteFoodSpot: (id: string) => Promise<void>;
  saveTransport: (payload: Record<string, unknown>, id?: string) => Promise<unknown>;
  deleteTransport: (id: string) => Promise<void>;
  saveRuleSection: (slug: string, items: string[], title?: string) => Promise<unknown>;
  saveQuickLink: (id: string, payload: { label: string; path: string }) => Promise<unknown>;

  // Feedback mutations
  addFeedback: (item: { name: string; role: string; message: string }) => Promise<unknown>;
  triageFeedback: (id: string, status: string, admin_notes?: string) => Promise<unknown>;
  deleteFeedback: (id: string) => Promise<void>;
}

const DataContext = createContext<DataContextType | undefined>(undefined);

const FALLBACK_MATCHES: ApiMatch[] = STATIC_SCHEDULE_MATCHES.map((m) => ({
  id: String(m.id),
  matchNumber: m.id,
  match_number: m.id,
  stage: m.stage || null,
  date: m.date,
  session: m.session,
  time: m.session === "Morning" ? "8:00 AM - 11:00 AM" : "1:00 PM - 4:00 PM",
  teamA: m.team1,
  teamB: m.team2,
  team1: m.team1,
  team2: m.team2,
  venue: m.venue,
  status: "upcoming",
  version: 1,
}));

export function DataProvider({ children }: { children: React.ReactNode }) {
  const queryClient = useQueryClient();
  const { isAuthenticated } = useAuth();

  // Connect live SSE stream for instant score, bracket, and announcement updates
  useTournamentLiveStream(true);

  const tournamentQuery = useQuery({
    queryKey: ["tournament", "current"],
    queryFn: ({ signal }) => apiRequest<TournamentInfo>("/tournament/current", { signal }),
  });

  const teamsQuery = useQuery({
    queryKey: ["teams"],
    queryFn: ({ signal }) => apiRequest<Team[]>("/teams?limit=250", { signal }),
  });

  const matchesQuery = useQuery({
    queryKey: ["matches"],
    queryFn: ({ signal }) => apiRequest<ApiMatch[]>("/matches?limit=250", { signal }),
    staleTime: 15_000,
  });

  const standingsQuery = useQuery({
    queryKey: ["standings"],
    queryFn: ({ signal }) => apiRequest<PointEntry[]>("/standings", { signal }),
    staleTime: 30_000,
  });

  const venuesQuery = useQuery({
    queryKey: ["venues"],
    queryFn: ({ signal }) => apiRequest<VenueItem[]>("/venues", { signal }),
  });

  const accQuery = useQuery({
    queryKey: ["logistics", "accommodations"],
    queryFn: ({ signal }) => apiRequest<AccommodationItem[]>("/logistics/accommodations", { signal }),
  });

  const foodQuery = useQuery({
    queryKey: ["logistics", "food-spots"],
    queryFn: ({ signal }) => apiRequest<FoodSpotItem[]>("/logistics/food-spots", { signal }),
  });

  const transportQuery = useQuery({
    queryKey: ["logistics", "transport"],
    queryFn: ({ signal }) => apiRequest<TransportItem[]>("/logistics/transport", { signal }),
  });

  const contactsQuery = useQuery({
    queryKey: ["logistics", "contacts"],
    queryFn: ({ signal }) => apiRequest<Record<string, unknown>[]>("/logistics/contacts", { signal }),
  });

  const galleryQuery = useQuery({
    queryKey: ["gallery"],
    queryFn: ({ signal }) => apiRequest<Record<string, unknown>[]>("/gallery?limit=100", { signal }),
  });

  const rulesQuery = useQuery({
    queryKey: ["content", "rules"],
    queryFn: ({ signal }) => apiRequest<RuleSectionItem[]>("/content/rules", { signal }),
  });

  const quickLinksQuery = useQuery({
    queryKey: ["content", "quick-links"],
    queryFn: ({ signal }) => apiRequest<QuickLinkItem[]>("/content/quick-links", { signal }),
  });

  const placesQuery = useQuery({
    queryKey: ["content", "places"],
    queryFn: ({ signal }) => apiRequest<Record<string, unknown>[]>("/content/places", { signal }),
  });

  const feedbackQuery = useQuery({
    queryKey: ["feedback"],
    queryFn: ({ signal }) => apiRequest<Record<string, unknown>[]>("/feedback?limit=200", { signal }),
    enabled: isAuthenticated,
  });

  const invalidateMatches = () => {
    queryClient.invalidateQueries({ queryKey: ["matches"] });
    queryClient.invalidateQueries({ queryKey: ["match"] });
    queryClient.invalidateQueries({ queryKey: ["standings"] });
  };

  // --- Match Actions ---
  const addMatchMut = useMutation({
    mutationFn: (payload) => apiRequest("/matches", { method: "POST", body: payload }),
    onSuccess: invalidateMatches,
  });

  const updateMatchMut = useMutation({
    mutationFn: ({ id, payload }: { id: string; payload: Record<string, unknown> }) =>
      apiRequest<{ version?: number }>(`/matches/${id}`, { method: "PATCH", body: payload }),
    onSuccess: invalidateMatches,
  });

  const updateScoreMut = useMutation({
    mutationFn: ({ id, payload }: { id: string; payload: Record<string, unknown> }) =>
      apiRequest<{ advanced_downstream_matches?: unknown[] }>(`/matches/${id}/score`, { method: "PATCH", body: payload }),
    onSuccess: invalidateMatches,
  });

  const deleteMatchMut = useMutation({
    mutationFn: (id: string) => apiRequest<void>(`/matches/${id}`, { method: "DELETE" }),
    onSuccess: invalidateMatches,
  });

  // --- Team Actions ---
  const invalidateTeams = () => {
    queryClient.invalidateQueries({ queryKey: ["teams"] });
    queryClient.invalidateQueries({ queryKey: ["tournament"] });
    queryClient.invalidateQueries({ queryKey: ["standings"] });
  };

  const createTeam = async (payload) => {
    const res = await apiRequest("/teams", { method: "POST", body: payload });
    invalidateTeams();
    return res;
  };

  const updateTeam = async (id: string, payload: Record<string, unknown>) => {
    const res = await apiRequest(`/teams/${id}`, { method: "PATCH", body: payload });
    invalidateTeams();
    invalidateMatches();
    return res;
  };

  const deleteTeam = async (id: string) => {
    await apiRequest(`/teams/${id}`, { method: "DELETE" });
    invalidateTeams();
  };

  // --- Venue Actions ---
  const invalidateVenues = () => {
    queryClient.invalidateQueries({ queryKey: ["venues"] });
    queryClient.invalidateQueries({ queryKey: ["matches"] });
  };

  const createVenue = async (payload: Record<string, unknown>) => {
    const res = await apiRequest<{ id: string }>("/venues", { method: "POST", body: payload });
    invalidateVenues();
    return res;
  };

  const updateVenue = async (id: string, payload: Record<string, unknown>) => {
    const res = await apiRequest(`/venues/${id}`, { method: "PATCH", body: payload });
    invalidateVenues();
    return res;
  };

  const uploadVenuePhoto = async (id: string, file: File) => {
    const fd = new FormData();
    fd.append("file", file);
    const res = await apiRequest(`/venues/${id}/image`, { method: "POST", formData: fd });
    invalidateVenues();
    return res;
  };

  const deleteVenue = async (id: string) => {
    await apiRequest(`/venues/${id}`, { method: "DELETE" });
    invalidateVenues();
  };

  // --- Gallery Actions ---
  const uploadGalleryPhoto = async (file: File, caption: string, category = "matches") => {
    const fd = new FormData();
    fd.append("file", file);
    fd.append("caption", caption);
    fd.append("category", category);
    const res = await apiRequest("/gallery", { method: "POST", formData: fd });
    queryClient.invalidateQueries({ queryKey: ["gallery"] });
    return res;
  };

  const deleteGalleryPhoto = async (id: string) => {
    await apiRequest(`/gallery/${id}`, { method: "DELETE" });
    queryClient.invalidateQueries({ queryKey: ["gallery"] });
  };

  // --- Logistics & Content Actions ---
  const saveAccommodation = async (payload: Record<string, unknown>, id?: string) => {
    const res = id
      ? await apiRequest(`/logistics/accommodations/${id}`, { method: "PATCH", body: payload })
      : await apiRequest("/logistics/accommodations", { method: "POST", body: payload });
    queryClient.invalidateQueries({ queryKey: ["logistics", "accommodations"] });
    return res;
  };

  const deleteAccommodation = async (id: string) => {
    await apiRequest(`/logistics/accommodations/${id}`, { method: "DELETE" });
    queryClient.invalidateQueries({ queryKey: ["logistics", "accommodations"] });
  };

  const saveFoodSpot = async (payload: Record<string, unknown>, id?: string) => {
    const res = id
      ? await apiRequest(`/logistics/food-spots/${id}`, { method: "PATCH", body: payload })
      : await apiRequest("/logistics/food-spots", { method: "POST", body: payload });
    queryClient.invalidateQueries({ queryKey: ["logistics", "food-spots"] });
    return res;
  };

  const deleteFoodSpot = async (id: string) => {
    await apiRequest(`/logistics/food-spots/${id}`, { method: "DELETE" });
    queryClient.invalidateQueries({ queryKey: ["logistics", "food-spots"] });
  };

  const saveTransport = async (payload: Record<string, unknown>, id?: string) => {
    const res = id
      ? await apiRequest(`/logistics/transport/${id}`, { method: "PATCH", body: payload })
      : await apiRequest("/logistics/transport", { method: "POST", body: payload });
    queryClient.invalidateQueries({ queryKey: ["logistics", "transport"] });
    return res;
  };

  const deleteTransport = async (id: string) => {
    await apiRequest(`/logistics/transport/${id}`, { method: "DELETE" });
    queryClient.invalidateQueries({ queryKey: ["logistics", "transport"] });
  };

  const saveRuleSection = async (slug: string, items: string[], title?: string) => {
    const res = await apiRequest(`/content/rules/${slug}`, {
      method: "PATCH",
      body: title ? { title, items } : { items },
    });
    queryClient.invalidateQueries({ queryKey: ["content", "rules"] });
    return res;
  };

  const saveQuickLink = async (id: string, payload: { label: string; path: string }) => {
    const res = await apiRequest(`/content/quick-links/${id}`, {
      method: "PATCH",
      body: payload,
    });
    queryClient.invalidateQueries({ queryKey: ["content", "quick-links"] });
    return res;
  };

  // --- Feedback Actions ---
  const addFeedback = async (item: { name: string; role: string; message: string }) => {
    const res = await apiRequest("/feedback", {
      method: "POST",
      body: { name: item.name, role: item.role, message: item.message },
    });
    if (isAuthenticated) {
      queryClient.invalidateQueries({ queryKey: ["feedback"] });
    }
    return res;
  };

  const triageFeedback = async (id: string, status: string, admin_notes?: string) => {
    const res = await apiRequest<Record<string, unknown>>(`/feedback/${id}`, {
      method: "PATCH",
      body: { status, admin_notes },
    });
    queryClient.setQueryData(["feedback"], (old: Record<string, unknown>[] | undefined) =>
      Array.isArray(old)
        ? old.map((item) => (item.id === id ? { ...item, ...res, status: res?.status ?? status } : item))
        : old
    );
    await queryClient.invalidateQueries({ queryKey: ["feedback"] });
    return res;
  };

  const deleteFeedback = async (id: string) => {
    await apiRequest(`/feedback/${id}`, { method: "DELETE" });
    queryClient.setQueryData(["feedback"], (old: Record<string, unknown>[] | undefined) =>
      Array.isArray(old) ? old.filter((item) => item.id !== id) : old
    );
    await queryClient.invalidateQueries({ queryKey: ["feedback"] });
  };

  return (
    <DataContext.Provider
      value={{
        tournament: tournamentQuery.data ?? null,
        teams: (teamsQuery.data as Team[]) ?? TEAMS,
        matches: matchesQuery.data ?? FALLBACK_MATCHES,
        pointsTable: standingsQuery.data ?? [],
        venues: venuesQuery.data ?? VENUES,
        accommodation: accQuery.data ?? ACCOMMODATION,
        foodSpots: foodQuery.data ?? FOOD_SPOTS,
        transport: transportQuery.data ?? TRANSPORT,
        contacts: contactsQuery.data ?? CONTACTS,
        galleryImages: galleryQuery.data ?? GALLERY_IMAGES,
        rules: RULES,
        ruleSections: rulesQuery.data ?? [],
        touristPlaces: placesQuery.data ?? [],
        quickLinks: quickLinksQuery.data ?? [],
        feedback: feedbackQuery.data ?? [],
        isLoading: matchesQuery.isLoading || teamsQuery.isLoading,

        addMatch: (payload) => addMatchMut.mutateAsync(payload),
        updateMatch: (match: Record<string, unknown>) => updateMatchMut.mutateAsync({ id: match.id, payload: match }),
        updateMatchScore: (id, payload) => updateScoreMut.mutateAsync({ id, payload }),
        deleteMatch: (id) => deleteMatchMut.mutateAsync(id),

        createTeam,
        updateTeam,
        deleteTeam,

        createVenue,
        updateVenue,
        uploadVenuePhoto,
        deleteVenue,

        uploadGalleryPhoto,
        deleteGalleryPhoto,

        saveAccommodation,
        deleteAccommodation,
        saveFoodSpot,
        deleteFoodSpot,
        saveTransport,
        deleteTransport,
        saveRuleSection,
        saveQuickLink,

        addFeedback,
        triageFeedback,
        deleteFeedback,
      }}
    >
      {children}
    </DataContext.Provider>
  );
}

export function useData() {
  const context = useContext(DataContext);
  if (context === undefined) {
    throw new Error("useData must be used within a DataProvider");
  }
  return context;
}
