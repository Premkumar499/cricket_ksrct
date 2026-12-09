import { useState, useEffect } from "react";
import { Link } from "react-router-dom";
import { ScrollArea, ScrollBar } from "@/components/ui/scroll-area";
import { Badge } from "@/components/ui/badge";
import { cn } from "@/lib/utils";
import MatchScheduleTable from "@/components/schedule/MatchScheduleTable";
import { SESSIONS } from "@/data/scheduleData";
import { TEAM_POOLS } from "@/data/teamsData";
import { useData } from "@/context/DataContext";

const MatchTimeView = ({ scheduleMatches }: { scheduleMatches?: any[] }) => {
  const { matches: ctxMatches } = useData();
  const allMatches = scheduleMatches || ctxMatches;

  const resolveTeamName = (teamName: string): string => {
    if (!teamName) return "TBD";
    const winnerMatch = teamName.match(/Winner of Match (\d+)/i);
    if (winnerMatch) {
      const matchNo = Number(winnerMatch[1]);
      const sourceMatch = allMatches.find(
        (m) => (m.matchNumber ?? m.id) === matchNo || String(m.matchNumber ?? m.id) === String(matchNo)
      );
      if (sourceMatch && sourceMatch.winner) {
        return resolveTeamName(sourceMatch.winner);
      }
    }
    return teamName;
  };

  const dates = Array.from(new Set(allMatches.map((m) => m.date)));
  const [selectedDate, setSelectedDate] = useState(dates[0] || "17 Dec 2026");
  const [selectedSession, setSelectedSession] = useState("Morning");

  useEffect(() => {
    if (dates.length > 0 && !dates.includes(selectedDate)) {
      setSelectedDate(dates[0]);
    }
  }, [dates, selectedDate]);

  const matches = allMatches.filter(
    (m) => m.date === selectedDate && m.session === selectedSession
  );

  useEffect(() => {
    const handleScrollToMatch = (event: CustomEvent) => {
      const { matchId } = event.detail;
      const targetMatch = allMatches.find(
        (m) => String(m.matchNumber ?? m.id) === String(matchId)
      );

      if (targetMatch) {
        setSelectedDate(targetMatch.date);
        setSelectedSession(targetMatch.session);

        setTimeout(() => {
          const element = document.getElementById(`match-card-${matchId}`);
          if (element) {
            element.scrollIntoView({ behavior: "smooth", block: "center" });
            element.classList.add("ring-2", "ring-primary", "scale-[1.02]");
            setTimeout(() => {
              element.classList.remove("ring-2", "ring-primary", "scale-[1.02]");
            }, 2000);
          }
        }, 100);
      }
    };

    window.addEventListener("scrollToMatch", handleScrollToMatch as EventListener);
    return () => window.removeEventListener("scrollToMatch", handleScrollToMatch as EventListener);
  }, [allMatches]);

  return (
    <div className="space-y-6 animate-in fade-in slide-in-from-bottom-4 duration-500">
      <MatchScheduleTable />

      <div className="space-y-2">
        <h3 className="px-1 text-sm font-medium text-muted-foreground">Select Date</h3>
        <ScrollArea className="w-full whitespace-nowrap rounded-xl border border-border/50 bg-secondary/5 p-1">
          <div className="flex w-max space-x-2 p-1">
            {dates.map((date) => (
              <button
                key={date}
                onClick={() => setSelectedDate(date)}
                className={cn(
                  "flex-shrink-0 rounded-lg px-4 py-2 text-sm font-medium transition-all duration-200",
                  selectedDate === date
                    ? "bg-primary text-primary-foreground shadow-md scale-105"
                    : "bg-background hover:bg-secondary/20 text-muted-foreground hover:text-foreground border border-transparent hover:border-border/50"
                )}
              >
                {date}
              </button>
            ))}
          </div>
          <ScrollBar orientation="horizontal" className="invisible" />
        </ScrollArea>
      </div>

      <div className="grid grid-cols-2 gap-3 p-1 bg-secondary/10 rounded-xl">
        {SESSIONS.map((session) => (
          <button
            key={session.id}
            onClick={() => setSelectedSession(session.id)}
            className={cn(
              "flex items-center justify-center gap-2 py-2.5 rounded-lg text-sm font-bold transition-all duration-300",
              selectedSession === session.id
                ? "bg-white dark:bg-zinc-800 text-primary shadow-sm ring-1 ring-border/50"
                : "text-muted-foreground hover:bg-white/50 dark:hover:bg-zinc-800/50"
            )}
          >
            <session.icon
              className={cn(
                "h-4 w-4",
                selectedSession === session.id ? "text-primary" : "text-muted-foreground"
              )}
            />
            {session.label}
          </button>
        ))}
      </div>

      <div className="space-y-4">
        <h3 className="px-1 text-sm font-medium text-muted-foreground flex justify-between items-center">
          <span>Scheduled Matches</span>
          <span className="text-xs bg-primary/10 text-primary px-2 py-0.5 rounded-full">
            {matches.length} Matches
          </span>
        </h3>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
          {matches.map((match) => {
            const mNum = match.matchNumber ?? match.id;
            const t1 = resolveTeamName(match.team1);
            const t2 = resolveTeamName(match.team2);
            const p1 = match.team1_pool || TEAM_POOLS[t1];
            const p2 = match.team2_pool || TEAM_POOLS[t2];
            return (
              <Link
                key={match.id}
                to={`/match/${mNum}`}
                id={`match-card-${mNum}`}
                className="flex items-center justify-between p-4 rounded-xl bg-card border border-border/50 shadow-sm hover:shadow-md hover:border-primary/30 transition-all duration-300 group"
              >
                <div className="flex flex-col gap-2 w-full">
                  <div className="flex justify-between items-start">
                    <div className="flex items-center gap-2">
                      <span className="text-xs font-bold text-muted-foreground uppercase tracking-wider">
                        Match #{mNum}
                        {match.stage ? ` (${match.stage})` : ""}
                      </span>
                      {match.status === "live" && (
                        <Badge variant="destructive" className="text-[10px] animate-pulse">
                          LIVE
                        </Badge>
                      )}
                    </div>
                    <div className="flex flex-col items-end gap-1">
                      <span className="text-primary font-bold text-base text-right leading-none">
                        Ground : {match.venue}
                      </span>
                      <span className="text-xs text-muted-foreground font-medium text-right">
                        {match.date} • {SESSIONS.find((s) => s.id === match.session)?.time}
                      </span>
                    </div>
                  </div>
                  <div className="flex flex-col items-start gap-1 mt-2">
                    <div className="w-full flex justify-between items-center">
                      <span className="font-bold text-foreground text-sm sm:text-base group-hover:text-primary transition-colors">
                        {t1}{" "}
                        {p1 && (
                          <span className="text-muted-foreground font-normal text-xs">({p1})</span>
                        )}
                      </span>
                      {match.team1Score && (
                        <span className="font-mono font-bold text-sm text-primary">
                          {match.team1Score}
                        </span>
                      )}
                    </div>
                    <span className="text-[10px] text-yellow-500 font-bold uppercase tracking-wide pl-1">
                      vs
                    </span>
                    <div className="w-full flex justify-between items-center">
                      <span className="font-bold text-foreground text-sm sm:text-base group-hover:text-primary transition-colors">
                        {t2}{" "}
                        {p2 && (
                          <span className="text-muted-foreground font-normal text-xs">({p2})</span>
                        )}
                      </span>
                      {match.team2Score && (
                        <span className="font-mono font-bold text-sm text-primary">
                          {match.team2Score}
                        </span>
                      )}
                    </div>
                    {match.result && (
                      <p className="text-xs text-secondary font-semibold pt-1">🏆 {match.result}</p>
                    )}
                  </div>
                </div>
              </Link>
            );
          })}
        </div>

        {matches.length === 0 && (
          <div className="text-center py-10 text-muted-foreground">
            <p>No matches scheduled for this session.</p>
          </div>
        )}
      </div>
    </div>
  );
};

export default MatchTimeView;
