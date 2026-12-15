import AppLayout from "@/components/layout/AppLayout";
import { Trophy } from "lucide-react";
import MatchCard from "@/components/matches/MatchCard";
import { useData } from "@/context/data-context";

const Results = () => {
  const { matches } = useData();

  const resultMatches = matches
    .filter((m) => m.status === "completed" || m.status === "live")
    .map((m) => ({
      id: m.id,
      matchNumber: m.matchNumber || m.match_number || 0,
      team1: m.team1 || "Team 1",
      team2: m.team2 || "Team 2",
      venue: m.venue || "Ground Not Selected",
      date: m.date,
      time: m.time,
      status: m.status,
      team1Score: m.team1Score || m.scores?.teamA || undefined,
      team2Score: m.team2Score || m.scores?.teamB || undefined,
      winner: m.winner || undefined,
      playerOfMatch: m.playerOfMatch || undefined,
    }));

  return (
    <AppLayout>
      <div className="p-3 sm:p-4 pb-6 sm:pb-8 space-y-3 sm:space-y-4">
        <h1 className="text-lg sm:text-2xl font-bold text-foreground flex items-center gap-2">
          <Trophy className="h-5 w-5 sm:h-6 sm:w-6 text-primary" />
          Match Results
        </h1>

        <div className="space-y-2.5 sm:space-y-3">
          {resultMatches.length > 0 ? (
            resultMatches.map((match) => <MatchCard key={match.id} match={match} />)
          ) : (
            <p className="text-center text-xs sm:text-base text-muted-foreground py-6 sm:py-8">
              No live or completed match results recorded yet.
            </p>
          )}
        </div>
      </div>
    </AppLayout>
  );
};

export default Results;
