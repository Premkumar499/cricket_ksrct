import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { Card, CardHeader, CardTitle, CardContent } from "@/components/ui/card";
import { cn } from "@/lib/utils";
import { useData, type ApiMatch } from "@/context/data-context";

const MatchCell = ({ match, className }: { match?: ApiMatch; className?: string }) => {
  const isClickable = Boolean(match);
  const mNum = match?.matchNumber ?? match?.id;

  const handleClick = () => {
    if (match) {
      const event = new CustomEvent("scrollToMatch", {
        detail: { matchId: mNum },
      });
      window.dispatchEvent(event);
    }
  };

  return (
    <TableCell
      onClick={handleClick}
      className={cn(
        "text-center",
        isClickable && "cursor-pointer text-primary font-bold transition-colors",
        !isClickable && "text-muted-foreground",
        className
      )}
    >
      {match ? (
        match.stage ? (
          <div className="leading-tight">
            <div>{String(match.stage)}</div>
            <div>{String(mNum ?? "")}</div>
          </div>
        ) : (
          String(mNum ?? "")
        )
      ) : (
        "—"
      )}
    </TableCell>
  );
};

const MatchScheduleTable = () => {
  const { matches: allMatches } = useData();
  const dates = Array.from(new Set(allMatches.map((m) => m.date)));
  const sessions = ["Morning", "Afternoon"] as const;

  const rows = dates
    .flatMap((date) =>
      sessions.map((session) => ({
        date,
        session,
        matches: allMatches.filter((m) => m.date === date && m.session === session),
      }))
    )
    .filter((r) => r.matches.length > 0);

  const maxCols = Math.max(...rows.map((r) => r.matches.length), 1);

  return (
    <Card className="glass-card border-border/50 shadow-sm overflow-hidden mb-6">
      <CardHeader className="bg-primary/5 py-3 px-4 sm:py-4 sm:px-6 border-b border-border/50">
        <CardTitle className="text-base sm:text-lg font-bold text-primary">Match Schedule Matrix</CardTitle>
      </CardHeader>
      <CardContent className="p-0">
        <div className="overflow-x-auto">
          <Table className="text-xs sm:text-sm">
            <TableHeader>
              <TableRow className="bg-muted/50">
                <TableHead className="hf-cell min-w-[85px] sm:min-w-[110px] px-2.5 py-2 sm:px-4 sm:py-3 font-bold text-primary">
                  Dates
                </TableHead>
                <TableHead className="hf-cell px-2 py-2 sm:px-4 sm:py-3 font-bold text-primary">Session</TableHead>
                {Array.from({ length: maxCols }, (_, idx) => (
                  <TableHead key={idx} className="hf-cell px-2 py-2 sm:px-4 sm:py-3 text-center font-bold text-foreground">
                    M{idx + 1}
                  </TableHead>
                ))}
              </TableRow>
            </TableHeader>
            <TableBody>
              {rows.map((row) => (
                <TableRow key={`${row.date}-${row.session}`}>
                  <TableCell className="font-bold bg-muted/20 whitespace-nowrap px-2.5 py-2 sm:px-4 sm:py-3">
                    {row.date}
                  </TableCell>
                  <TableCell className="px-2 py-2 sm:px-4 sm:py-3">{row.session === "Morning" ? "FN" : "AN"}</TableCell>
                  {Array.from({ length: maxCols }, (_, idx) => (
                    <MatchCell key={idx} match={row.matches[idx]} />
                  ))}
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </div>
      </CardContent>
    </Card>
  );
};

export default MatchScheduleTable;
