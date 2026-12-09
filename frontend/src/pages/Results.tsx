import AppLayout from "@/components/layout/AppLayout";
import { Card } from "@/components/ui/card";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { Trophy } from "lucide-react";
import MatchCard from "@/components/matches/MatchCard";
import { useData } from "@/context/DataContext";

const Results = () => {
  const { matches, pointsTable } = useData();

  const resultMatches = matches
    .filter((m) => m.status === "completed" || m.status === "live")
    .map((m) => ({
      id: m.id,
      matchNumber: m.matchNumber || m.match_number || 0,
      team1: m.team1 || "Team 1",
      team2: m.team2 || "Team 2",
      venue: m.venue || "TBD",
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
      <div className="p-4 pb-8 space-y-4">
        <h1 className="text-2xl font-bold text-foreground flex items-center gap-2">
          <Trophy className="h-6 w-6 text-primary" />
          Results & Standings
        </h1>

        <Tabs defaultValue="results" className="w-full">
          <TabsList className="relative z-10 w-full grid grid-cols-2 mb-6 h-auto p-1 bg-secondary/5 border border-border/40 backdrop-blur-sm rounded-xl">
            <TabsTrigger
              value="results"
              className="data-[state=active]:bg-primary data-[state=active]:text-primary-foreground py-2.5 rounded-lg font-semibold"
            >
              Match Results ({resultMatches.length})
            </TabsTrigger>
            <TabsTrigger
              value="points"
              className="data-[state=active]:bg-primary data-[state=active]:text-primary-foreground py-2.5 rounded-lg font-semibold"
            >
              Standings & NRR
            </TabsTrigger>
          </TabsList>

          <TabsContent value="results" className="space-y-3">
            {resultMatches.length > 0 ? (
              resultMatches.map((match) => <MatchCard key={match.id} match={match} />)
            ) : (
              <p className="text-center text-muted-foreground py-8">
                No live or completed match results recorded yet.
              </p>
            )}
          </TabsContent>

          <TabsContent value="points" className="mt-4">
            <Card className="bg-card/80 backdrop-blur-lg border border-border/50 shadow-sm overflow-hidden">
              <div className="overflow-x-auto">
                <Table>
                  <TableHeader>
                    <TableRow className="bg-secondary border-none">
                      <TableHead className="text-white font-bold">#</TableHead>
                      <TableHead className="text-white font-bold">Team</TableHead>
                      <TableHead className="text-white font-bold text-center">Pool</TableHead>
                      <TableHead className="text-white font-bold text-center">P</TableHead>
                      <TableHead className="text-white font-bold text-center">W</TableHead>
                      <TableHead className="text-white font-bold text-center">L</TableHead>
                      <TableHead className="text-white font-bold text-center">Pts</TableHead>
                      <TableHead className="text-white font-bold text-right">NRR</TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {pointsTable.map((row: Record<string, unknown>, index: number) => (
                      <TableRow
                        key={row.team_id || row.teamId || index}
                        className={`${
                          index % 2 === 0 ? "bg-background/30" : "bg-transparent"
                        } border-border/50`}
                      >
                        <TableCell className="font-medium">{row.position ?? index + 1}</TableCell>
                        <TableCell className="font-bold text-foreground">{row.team}</TableCell>
                        <TableCell className="text-center text-xs text-muted-foreground">
                          {row.pool || "-"}
                        </TableCell>
                        <TableCell className="text-center">{row.played}</TableCell>
                        <TableCell className="text-center text-green-600 font-bold">
                          {row.won}
                        </TableCell>
                        <TableCell className="text-center text-destructive">{row.lost}</TableCell>
                        <TableCell className="text-center font-black text-secondary">
                          {row.points}
                        </TableCell>
                        <TableCell className="text-right font-mono">
                          {row.nrr_display ?? Number(row.nrr || 0).toFixed(3)}
                        </TableCell>
                      </TableRow>
                    ))}
                  </TableBody>
                </Table>
              </div>
            </Card>
          </TabsContent>
        </Tabs>
      </div>
    </AppLayout>
  );
};

export default Results;
