import { useParams, useNavigate } from "react-router-dom";
import { useQuery } from "@tanstack/react-query";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { ArrowLeft, Navigation, Trophy } from "lucide-react";
import AppLayout from "@/components/layout/AppLayout";
import { useData, type ApiMatch } from "@/context/DataContext";
import { apiRequest } from "@/lib/apiClient";

const MatchDetails = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const { matches } = useData();

  const cachedMatch = matches.find(
    (m) => String(m.matchNumber) === id || String(m.id) === id
  );

  const detailQuery = useQuery({
    queryKey: ["match", id],
    queryFn: ({ signal }) => apiRequest<ApiMatch>(`/matches/${id}`, { signal }),
    enabled: Boolean(id),
    initialData: cachedMatch,
  });

  const match = detailQuery.data ?? cachedMatch;

  if (detailQuery.isLoading && !match) {
    return (
      <AppLayout>
        <div className="flex items-center justify-center min-h-[50vh]">
          <div className="h-8 w-8 animate-spin rounded-full border-4 border-primary border-t-transparent" />
        </div>
      </AppLayout>
    );
  }

  if (!match) {
    return (
      <AppLayout>
        <div className="flex flex-col items-center justify-center min-h-[50vh] space-y-4">
          <h1 className="text-2xl font-bold">Match Not Found</h1>
          <Button onClick={() => navigate("/schedule")}>Back to Schedule</Button>
        </div>
      </AppLayout>
    );
  }

  const mNum = match.matchNumber ?? match.match_number ?? match.id;
  const mapLink = (match as any)?.venue_details?.map_link;

  return (
    <AppLayout>
      <div className="container max-w-2xl mx-auto p-4 space-y-6 animate-in fade-in slide-in-from-bottom-4 duration-500">
        <Button
          variant="ghost"
          className="gap-2 pl-0 hover:bg-transparent hover:text-primary"
          onClick={() => navigate("/schedule")}
        >
          <ArrowLeft className="h-4 w-4" /> Back to Schedule
        </Button>

        <div className="flex flex-col gap-4 w-full p-6 rounded-xl bg-card border border-border/50 shadow-md">
          <div className="flex justify-between items-start">
            <div className="space-y-1">
              <span className="text-sm font-bold text-muted-foreground uppercase tracking-wider block">
                Match #{mNum}
                {match.stage ? ` • ${match.stage}` : ""}
              </span>
              <Badge
                variant={
                  match.status === "live"
                    ? "destructive"
                    : match.status === "completed"
                    ? "default"
                    : "secondary"
                }
              >
                {match.status === "live" ? "🔴 LIVE" : match.status?.toUpperCase()}
              </Badge>
            </div>
            <div className="flex flex-col items-end gap-1">
              <span className="text-primary font-bold text-lg text-right leading-none">
                Ground : {match.venue}
              </span>
              <span className="text-sm text-muted-foreground font-medium text-right">
                {match.date} • {match.time}
              </span>
              {match.overs_per_side && (
                <span className="text-xs text-muted-foreground">
                  Format: {match.overs_per_side} Overs / Side
                </span>
              )}
            </div>
          </div>

          <div className="flex flex-col gap-3 mt-4 pt-4 border-t border-border/50">
            <div className="flex justify-between items-center">
              <span className="font-bold text-foreground text-xl sm:text-2xl">{match.team1}</span>
              {match.team1Score && (
                <span className="font-mono font-bold text-xl text-primary">{match.team1Score}</span>
              )}
            </div>
            <span className="text-xs text-yellow-500 font-bold uppercase tracking-wide pl-1">
              vs
            </span>
            <div className="flex justify-between items-center">
              <span className="font-bold text-foreground text-xl sm:text-2xl">{match.team2}</span>
              {match.team2Score && (
                <span className="font-mono font-bold text-xl text-primary">{match.team2Score}</span>
              )}
            </div>
          </div>

          {(match.result || match.winner || match.playerOfMatch) && (
            <div className="mt-2 p-4 rounded-lg bg-secondary/10 border border-secondary/20 space-y-1">
              {(match.result || match.winner) && (
                <p className="font-semibold text-secondary flex items-center gap-2">
                  <Trophy className="h-4 w-4" />
                  {match.result || `${match.winner} won`}
                </p>
              )}
              {match.playerOfMatch && (
                <p className="text-sm text-muted-foreground">
                  Player of the Match: <strong className="text-foreground">{match.playerOfMatch}</strong>
                </p>
              )}
            </div>
          )}

          {mapLink && (
            <div className="pt-2">
              <Button variant="outline" className="w-full gap-2" asChild>
                <a href={mapLink} target="_blank" rel="noopener noreferrer">
                  <Navigation className="h-4 w-4" /> Open Ground Directions
                </a>
              </Button>
            </div>
          )}
        </div>
      </div>
    </AppLayout>
  );
};

export default MatchDetails;
