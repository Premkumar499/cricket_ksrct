import { useState, useMemo } from "react";
import AppLayout from "@/components/layout/AppLayout";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { useData } from "@/context/data-context";
import FixturesView from "@/components/schedule/FixturesView";
import MatchTimeView from "@/components/schedule/MatchTimeView";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Badge } from "@/components/ui/badge";
import { Search, X } from "lucide-react";
import { TEAM_POOLS } from "@/data/teamsData";

const Schedule = () => {
  const { matches } = useData();
  const [activeTab, setActiveTab] = useState("match-time");
  const [searchOpen, setSearchOpen] = useState(false);
  const [searchQuery, setSearchQuery] = useState("");

  const filteredMatches = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    if (!q) return matches;
    return matches.filter((m) => {
      const mNum = String(m.matchNumber ?? m.match_number ?? m.id ?? "");
      const t1 = (m.team1 || "").toLowerCase();
      const t2 = (m.team2 || "").toLowerCase();
      const p1 = (m.team1_pool || (m.team1 ? TEAM_POOLS[m.team1] : "") || "").toLowerCase();
      const p2 = (m.team2_pool || (m.team2 ? TEAM_POOLS[m.team2] : "") || "").toLowerCase();
      return (
        t1.includes(q) ||
        t2.includes(q) ||
        mNum.includes(q) ||
        `match ${mNum}`.includes(q) ||
        `#${mNum}`.includes(q) ||
        p1.includes(q) ||
        p2.includes(q)
      );
    });
  }, [matches, searchQuery]);

  const resolveTeamName = (teamName?: string): string => {
    if (!teamName) return "";
    const winnerMatch = teamName.match(/Winner of Match (\d+)/i);
    if (winnerMatch) {
      const matchNo = Number(winnerMatch[1]);
      const sourceMatch = matches.find(
        (m) => m.matchNumber === matchNo || m.match_number === matchNo
      );
      if (sourceMatch && sourceMatch.winner) {
        return resolveTeamName(sourceMatch.winner);
      }
    }
    return teamName;
  };

  return (
    <AppLayout>
      <div className="p-4 space-y-4 pb-20">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div className="flex items-center justify-between gap-2">
            <h1 className="text-2xl font-bold text-foreground">Match Schedule</h1>
            {activeTab !== "pools" && !searchOpen && (
              <Button
                type="button"
                variant="outline"
                size="sm"
                onClick={() => setSearchOpen(true)}
                aria-label="Search matches"
                className="sm:hidden rounded-full border-primary/25 bg-white/80 text-primary hover:bg-primary/10 hover:text-primary shadow-sm gap-1.5 px-3"
              >
                <Search className="h-4 w-4" />
                <span className="text-xs font-medium">Search</span>
              </Button>
            )}
          </div>

          <div className="flex gap-2 items-center sm:justify-end">
            {activeTab !== "pools" && (!searchOpen ? (
              <Button
                type="button"
                variant="outline"
                size="sm"
                onClick={() => setSearchOpen(true)}
                aria-label="Search matches"
                className="hidden sm:inline-flex rounded-full border-primary/25 bg-white/80 text-primary hover:bg-primary/10 hover:text-primary shadow-sm gap-1.5 h-10 px-4"
              >
                <Search className="h-4 w-4" />
                <span className="text-sm font-medium">Search</span>
              </Button>
            ) : (
              <div className="relative flex-1 sm:w-72 sm:flex-initial">
                <Search className="absolute left-3.5 top-1/2 -translate-y-1/2 h-4 w-4 text-primary/70 pointer-events-none" />
                <Input
                  autoFocus
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  placeholder="University or match #..."
                  className="pl-9 pr-9 h-10 rounded-full bg-white/95 border-primary/30 shadow-sm focus-visible:ring-primary/40 text-sm"
                />
                <button
                  type="button"
                  onClick={() => {
                    if (searchQuery) {
                      setSearchQuery("");
                    } else {
                      setSearchOpen(false);
                    }
                  }}
                  aria-label={searchQuery ? "Clear search" : "Close search"}
                  className="absolute right-2.5 top-1/2 -translate-y-1/2 p-1 rounded-full text-muted-foreground hover:text-foreground hover:bg-muted/60 transition-colors"
                >
                  <X className="h-3.5 w-3.5" />
                </button>
              </div>
            ))}
          </div>
        </div>

        <Tabs value={activeTab} onValueChange={setActiveTab} className="w-full">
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
            {filteredMatches.length === 0 ? (
              <p className="text-center text-muted-foreground py-10">No matches found</p>
            ) : (
              filteredMatches.map((match) => {
                const mNum = match.matchNumber || match.match_number;
                const t1Pool = match.team1_pool || (match.team1 ? TEAM_POOLS[match.team1] : null);
                const t2Pool = match.team2_pool || (match.team2 ? TEAM_POOLS[match.team2] : null);
                return (
                  <div
                    key={match.id}
                    className="block relative overflow-hidden rounded-xl glass-card border border-border/50 shadow-sm transition-all duration-300 group"
                  >
                    <div className="absolute top-0 left-0 w-1 h-full bg-primary" />
                    <div className="p-3 sm:p-4 flex flex-col gap-2 sm:gap-4">
                      <div className="flex justify-between items-center text-[11px] sm:text-xs text-muted-foreground">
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

                      <div className="flex flex-col gap-2 sm:gap-3">
                        <div className="flex justify-between items-center gap-2">
                          <div className="flex items-center gap-2 sm:gap-3 min-w-0">
                            <div className="w-6 h-6 sm:w-8 sm:h-8 rounded-full bg-blue-100 flex items-center justify-center text-sm sm:text-lg shadow-inner shrink-0">
                              🏏
                            </div>
                            <span className="font-bold text-xs sm:text-base text-foreground leading-tight">
                              {resolveTeamName(match.team1)}
                              {t1Pool && (
                                <span className="text-muted-foreground font-normal text-[10px] sm:text-xs ml-1">
                                  ({t1Pool})
                                </span>
                              )}
                            </span>
                          </div>
                          <span className="font-mono font-bold text-xs sm:text-base text-primary shrink-0">
                            {match.team1Score || "-"}
                          </span>
                        </div>

                        <div className="flex justify-between items-center gap-2">
                          <div className="flex items-center gap-2 sm:gap-3 min-w-0">
                            <div className="w-6 h-6 sm:w-8 sm:h-8 rounded-full bg-red-100 flex items-center justify-center text-sm sm:text-lg shadow-inner shrink-0">
                              🏏
                            </div>
                            <span className="font-bold text-xs sm:text-base text-foreground leading-tight">
                              {resolveTeamName(match.team2)}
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
                  </div>
                );
              })
            )}
          </TabsContent>

          <TabsContent value="match-time" className="space-y-3">
            <MatchTimeView scheduleMatches={filteredMatches} />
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
