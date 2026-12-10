import { useState } from "react";
import AppLayout from "@/components/layout/AppLayout";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { Image, Camera, Download } from "lucide-react";
import { useData } from "@/context/data-context";
import { resolveMediaUrl } from "@/lib/apiClient";

const galleryCategories = [
  { id: "opening", label: "Opening" },
  { id: "matches", label: "Matches" },
  { id: "awards", label: "Awards" },
];

const PAGE_SIZE = 10;

const Gallery = () => {
  const { galleryImages } = useData();
  const [selectedPhoto, setSelectedPhoto] = useState<{
    src: string;
    caption: string;
  } | null>(null);
  const [visibleByCategory, setVisibleByCategory] = useState<Record<string, number>>({});

  const handleDownload = async (src: string, caption: string) => {
    const filename = `${(caption || "gallery-photo").replace(/[^a-z0-9_-]+/gi, "-").toLowerCase()}.jpg`;
    try {
      const response = await fetch(src);
      const blob = await response.blob();
      const url = URL.createObjectURL(blob);
      const link = document.createElement("a");
      link.href = url;
      link.download = filename;
      document.body.appendChild(link);
      link.click();
      link.remove();
      URL.revokeObjectURL(url);
    } catch {
      window.open(src, "_blank", "noopener,noreferrer");
    }
  };

  return (
    <AppLayout>
      <div className="p-4 space-y-4">
        <h1 className="text-2xl font-bold text-foreground flex items-center gap-2">
          <Camera className="h-6 w-6 text-secondary" />
          Photo Gallery
        </h1>

        <Tabs defaultValue="opening" className="w-full">
          <TabsList className="w-full grid grid-cols-3 mb-6 h-auto p-1 bg-secondary/5 border border-border/40 backdrop-blur-sm rounded-xl">
            {galleryCategories.map((cat) => (
              <TabsTrigger
                key={cat.id}
                value={cat.id}
                className="data-[state=active]:bg-primary data-[state=active]:text-primary-foreground py-2.5 rounded-lg font-semibold transition-all"
              >
                {cat.label}
              </TabsTrigger>
            ))}
          </TabsList>

          {galleryCategories.map((cat) => {
            const catImages = galleryImages.filter(
              (img) => (img.category || "matches") === cat.id
            );
            const visibleCount = visibleByCategory[cat.id] ?? PAGE_SIZE;
            const visibleImages = catImages.slice(0, visibleCount);
            const hasMore = visibleCount < catImages.length;
            return (
              <TabsContent key={cat.id} value={cat.id}>
                <div className="grid grid-cols-2 md:grid-cols-3 gap-3">
                  {visibleImages.map((img) => {
                    const imgSrc = resolveMediaUrl(
                      img.thumbnail_url || img.image_url || img.src
                    );
                    const fullSrc = resolveMediaUrl(
                      img.image_url || img.src || img.thumbnail_url
                    );
                    return (
                      <Card
                        key={img.id}
                        onClick={() => {
                          if (fullSrc) {
                            setSelectedPhoto({
                              src: fullSrc,
                              caption: img.caption || "Tournament Photo",
                            });
                          }
                        }}
                        className={`glass-card overflow-hidden group border-border/60 ${fullSrc ? "cursor-pointer hover:border-primary/50 transition-colors" : ""
                          }`}
                      >
                        <div className="aspect-square bg-muted/30 flex items-center justify-center overflow-hidden">
                          {imgSrc ? (
                            <img
                              src={imgSrc}
                              alt={img.caption}
                              loading="lazy"
                              onError={(e) => {
                                const target = e.currentTarget;
                                if (!target.src.includes("placeholder.svg")) {
                                  target.src = "/placeholder.svg";
                                }
                              }}
                              className="w-full h-full object-cover transition-transform duration-500"
                            />
                          ) : (
                            <div className="text-center p-4">
                              <Image className="h-8 w-8 text-muted-foreground/60 mx-auto mb-2" />
                              <p className="text-xs text-muted-foreground/80">Photo coming soon</p>
                            </div>
                          )}
                        </div>
                        <div className="p-3 bg-white/40 backdrop-blur-sm">
                          <p className="text-xs font-bold text-foreground truncate">
                            {img.caption}
                          </p>
                        </div>
                      </Card>
                    );
                  })}
                </div>
                {hasMore && (
                  <div className="flex justify-center pt-6">
                    <Button
                      type="button"
                      variant="outline"
                      onClick={() =>
                        setVisibleByCategory((prev) => ({
                          ...prev,
                          [cat.id]: (prev[cat.id] ?? PAGE_SIZE) + PAGE_SIZE,
                        }))
                      }
                    >
                      Load Next {Math.min(PAGE_SIZE, catImages.length - visibleCount)} Photos
                    </Button>
                  </div>
                )}
                {catImages.length === 0 && (
                  <div className="text-center py-12">
                    <Image className="h-12 w-12 text-muted-foreground/30 mx-auto mb-4" />
                    <p className="text-muted-foreground">No photos available yet</p>
                  </div>
                )}
              </TabsContent>
            );
          })}
        </Tabs>

        <Dialog
          open={Boolean(selectedPhoto)}
          onOpenChange={(open) => {
            if (!open) setSelectedPhoto(null);
          }}
        >
          <DialogContent className="max-w-2xl p-4 sm:p-6">
            <DialogHeader>
              <DialogTitle className="pr-8 truncate">
                {selectedPhoto?.caption || "Photo"}
              </DialogTitle>
            </DialogHeader>
            {selectedPhoto && (
              <div className="space-y-4">
                <div className="max-h-[70vh] overflow-hidden rounded-lg bg-muted/30 flex items-center justify-center">
                  <img
                    src={selectedPhoto.src}
                    alt={selectedPhoto.caption}
                    className="max-h-[70vh] w-auto object-contain"
                  />
                </div>
                <div className="flex justify-end">
                  <Button
                    type="button"
                    onClick={() => handleDownload(selectedPhoto.src, selectedPhoto.caption)}
                    className="gap-2"
                  >
                    <Download className="h-4 w-4" />
                    Download Photo
                  </Button>
                </div>
              </div>
            )}
          </DialogContent>
        </Dialog>
      </div>
    </AppLayout>
  );
};

export default Gallery;
