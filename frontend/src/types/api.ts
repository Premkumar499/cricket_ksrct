export interface VenueItem {
  id: string;
  name: string;
  location?: string;
  address?: string;
  capacity?: string;
  pitch_type?: string;
  facilities?: string[];
  photo_url?: string | null;
  image?: string;
  map_url?: string;
  [key: string]: unknown;
}

export interface AccommodationItem {
  id: string;
  name: string;
  type?: string;
  distance?: string;
  contact?: string;
  capacity?: string;
  address?: string;
  notes?: string;
  [key: string]: unknown;
}

export interface FoodSpotItem {
  id: string;
  name: string;
  type?: string;
  timing?: string;
  location?: string;
  distance?: string;
  specialty?: string;
  [key: string]: unknown;
}

export interface TransportItem {
  id: string;
  route?: string;
  title?: string;
  mode?: string;
  timing?: string;
  contact?: string;
  notes?: string;
  [key: string]: unknown;
}

export interface ContactItem {
  id?: string;
  name: string;
  role: string;
  phone: string;
  email?: string;
  category?: string;
}

export interface GalleryItem {
  id: string;
  url?: string;
  image_url?: string;
  caption?: string;
  category?: string;
  created_at?: string;
  [key: string]: unknown;
}

export interface RuleSectionItem {
  id?: string;
  slug: string;
  title: string;
  items: string[];
  [key: string]: unknown;
}

export interface TouristPlaceItem {
  id: string;
  name: string;
  distance?: string;
  description?: string;
  image?: string;
  [key: string]: unknown;
}

export interface QuickLinkItem {
  id: string;
  label: string;
  path: string;
  [key: string]: unknown;
}

export interface FeedbackItem {
  id: string;
  name: string;
  role: string;
  message: string;
  status?: string;
  admin_notes?: string;
  created_at?: string;
  [key: string]: unknown;
}
