import { Link, useNavigate } from "react-router-dom";
import AppLayout from "@/components/layout/AppLayout";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { useData } from "@/context/DataContext";
import FixturesView from "@/components/schedule/FixturesView";
import MatchTimeView from "@/components/schedule/MatchTimeView";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { useAuth } from "@/context/AuthContext";
import { Edit2 } from "lucide-react";
import { TEAM_POOLS } from "@/data/teamsData";

const Schedule = () => {
  const { matches } = useData();
  const { isAuthenticated } = useAuth();
  const navigate = useNavigate();

  return (
    <AppLayout>
      <div className="p-4 space-y-4 pb-20">
        <div className="flex justify-between items-center gap-2">
          <h1 className="text-2xl font-bold text-foreground">Match Schedule</h1>
          <div className="flex gap-2 items-center">
            {isAuthenticated && (
              <Button onClick={() => navigate("/admin/matches")} className="gap-2">
                <Edit2 className="h-4 w-4" />
                <span className="hidden sm:inline">Manage Matches</span>
              </Button>
            )}
          </div>
        </div>

        <Tabs defaultValue="match-time" className="w-full">
          <TabsList className="w-full grid grid-cols-3 mb-6 h-auto p-1 bg-secondary/5 border border-border/40 backdrop-blur-sm rounded-xl">
            <TabsTrigger
              value="upcoming"
              className="data-[state=active]:bg-primary data-[state=active]:text-primary-foreground py-2.5 rounded-lg font-semibold transition-all"
            >
              All Fixtures
            </TabsTrigger>
            <TabsTrigger
              value="match-time"
              className="data-[state=active]:bg-primary data-[state=active]:text-primary-foreground py-2.5 rounded-lg font-semibold transition-all"
            >
              Match Time
            </TabsTrigger>
            <TabsTrigger
              value="pools"
              className="data-[state=active]:bg-primary data-[state=active]:text-primary-foreground py-2.5 rounded-lg font-semibold transition-all"
            >
              Pools
            </TabsTrigger>
          </TabsList>

          <TabsContent value="upcoming" className="space-y-4">
            {matches.map((match) => {
              const mNum = match.matchNumber || match.match_number;
              const t1Pool = match.team1_pool || (match.team1 ? TEAM_POOLS[match.team1] : null);
              const t2Pool = match.team2_pool || (match.team2 ? TEAM_POOLS[match.team2] : null);
              return (
                <Link
                  key={match.id}
                  to={`/match/${mNum}`}
                  className="block relative overflow-hidden rounded-xl glass-card border border-border/50 shadow-sm hover:shadow-md transition-all duration-300 group"
                >
                  <div className="absolute top-0 left-0 w-1 h-full bg-primary" />
                  <div className="p-4 flex flex-col gap-4">
                    <div className="flex justify-between items-center text-xs text-muted-foreground">
                      <div className="flex items-center gap-2">
                        <span className="font-bold text-primary">
                          MATCH {mNum}
                          {match.stage ? ` (${match.stage})` : ""}
                        </span>
                        {match.status === "live" && (
                          <Badge variant="destructive" className="animate-pulse text-[10px]">
                            LIVE
                          </Badge>
                        )}
                        {match.status === "completed" && (
                          <Badge variant="secondary" className="text-[10px]">
                            Completed
                          </Badge>
                        )}
                      </div>
                      <div className="flex items-center gap-2">
                        <span>{match.date}</span>
                        <span>•</span>
                        <span>{match.venue}</span>
                      </div>
                    </div>

                    <div className="flex flex-col gap-3">
                      <div className="flex justify-between items-center">
                        <div className="flex items-center gap-3">
                          <div className="w-8 h-8 rounded-full bg-blue-100 flex items-center justify-center text-lg shadow-inner">
                            🏏
                          </div>
                          <span className="font-bold text-foreground">
                            {match.team1}
                            {t1Pool && (
                              <span className="text-muted-foreground font-normal text-xs ml-1">
                                ({t1Pool})
                              </span>
                            )}
                          </span>
                        </div>
                        <span className="font-mono font-bold text-primary">
                          {match.team1Score || "-"}
                        </span>
                      </div>

                      <div className="flex justify-between items-center">
                        <div className="flex items-center gap-3">
                          <div className="w-8 h-8 rounded-full bg-red-100 flex items-center justify-center text-lg shadow-inner">
                            🏏
                          </div>
                          <span className="font-bold text-foreground">
                            {match.team2}
                            {t2Pool && (
                              <span className="text-muted-foreground font-normal text-xs ml-1">
                                ({t2Pool})
                              </span>
                            )}
                          </span>
                        </div>
                        <span className="font-mono font-bold text-primary">
                          {match.team2Score || "-"}
                        </span>
                      </div>

                      {match.result && (
                        <p className="text-xs font-semibold text-secondary pt-1 border-t border-border/40">
                          🏆 {match.result}
                        </p>
                      )}
                    </div>
                  </div>
                </Link>
              );
            })}
          </TabsContent>

          <TabsContent value="match-time" className="space-y-3">
            <MatchTimeView scheduleMatches={matches} />
          </TabsContent>

          <TabsContent value="pools">
            <FixturesView />
          </TabsContent>
        </Tabs>
      </div>
    </AppLayout>
  );
};

export default Schedule;
