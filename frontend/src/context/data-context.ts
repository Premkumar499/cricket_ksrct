import { createContext, useContext } from "react";
import type { Team, Match, PointEntry } from "@/data/mockData";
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

export interface DataContextType {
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

  addMatch: (match: Record<string, unknown>) => Promise<unknown>;
  updateMatch: (match: Record<string, unknown> & { id: string }) => Promise<{ version?: number }>;
  updateMatchScore: (matchId: string, payload: Record<string, unknown>) => Promise<{ advanced_downstream_matches?: unknown[] }>;
  deleteMatch: (id: string) => Promise<void>;

  createTeam: (payload: Record<string, unknown>) => Promise<unknown>;
  updateTeam: (id: string, payload: Record<string, unknown>) => Promise<unknown>;
  deleteTeam: (id: string) => Promise<void>;

  createVenue: (payload: Record<string, unknown>) => Promise<{ id: string }>;
  updateVenue: (id: string, payload: Record<string, unknown>) => Promise<unknown>;
  uploadVenuePhoto: (id: string, file: File) => Promise<unknown>;
  deleteVenue: (id: string) => Promise<void>;

  uploadGalleryPhoto: (file: File, caption: string, category?: string) => Promise<unknown>;
  deleteGalleryPhoto: (id: string) => Promise<void>;

  saveAccommodation: (payload: Record<string, unknown>, id?: string) => Promise<unknown>;
  deleteAccommodation: (id: string) => Promise<void>;
  saveFoodSpot: (payload: Record<string, unknown>, id?: string) => Promise<unknown>;
  deleteFoodSpot: (id: string) => Promise<void>;
  saveTransport: (payload: Record<string, unknown>, id?: string) => Promise<unknown>;
  deleteTransport: (id: string) => Promise<void>;
  saveRuleSection: (slug: string, items: string[], title?: string) => Promise<unknown>;
  saveQuickLink: (id: string, payload: { label: string; path: string }) => Promise<unknown>;

  addFeedback: (item: { name: string; role: string; message: string }) => Promise<unknown>;
  triageFeedback: (id: string, status: string, admin_notes?: string) => Promise<unknown>;
  deleteFeedback: (id: string) => Promise<void>;
}

export const DataContext = createContext<DataContextType | undefined>(undefined);

export function useData() {
  const context = useContext(DataContext);
  if (context === undefined) {
    throw new Error("useData must be used within a DataProvider");
  }
  return context;
}
