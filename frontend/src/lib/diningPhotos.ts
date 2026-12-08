export interface DiningPhoto {
  src: string;
  label: string;
  alt: string;
  sourceUrl: string;
}

const CAFE_PAGE = 'https://dining.uconn.edu/uc-cafes/';
const UNION_MARKET_PAGE = 'https://dining.uconn.edu/union-street-market/';
const COOP_PAGE = 'https://dining.uconn.edu/the-coop/';
const SAMBAZON_PAGE = 'https://dining.uconn.edu/sambazon-acai-bowls/';
const EARTH_WOK_PAGE = 'https://dining.uconn.edu/earth-wok-and-fire/';

const CAMPUS_CAFE: DiningPhoto = {
  src: 'https://dining.media.uconn.edu/wp-content/uploads/sites/125/2019/04/cafecover19.jpg',
  label: 'UConn campus dining',
  alt: 'Campus café seating at UConn',
  sourceUrl: CAFE_PAGE,
};

const VENUE_PHOTOS: { match: string; photo: DiningPhoto }[] = [
  {
    match: 'beanery',
    photo: {
      src: 'https://dining.media.uconn.edu/wp-content/uploads/sites/125/2016/10/beanery.jpg',
      label: 'The Beanery', alt: 'The Beanery café at UConn', sourceUrl: CAFE_PAGE,
    },
  },
  {
    match: 'bookworms',
    photo: {
      src: 'https://dining.media.uconn.edu/wp-content/uploads/sites/125/2016/09/P9330664-1024x769.jpg',
      label: 'Bookworms Café', alt: 'Bookworms Café in the UConn library', sourceUrl: CAFE_PAGE,
    },
  },
  {
    match: 'crossroads',
    photo: {
      src: 'https://dining.media.uconn.edu/wp-content/uploads/sites/125/2026/01/CrossRoads_Cafe_DIN_0006-1024x576.jpg',
      label: 'CrossRoads Café', alt: 'CrossRoads Café at UConn', sourceUrl: CAFE_PAGE,
    },
  },
  {
    match: 'earth, wok',
    photo: {
      src: 'https://dining.media.uconn.edu/wp-content/uploads/sites/125/2019/10/coverewok.jpg',
      label: 'Earth, Wok & Fire', alt: 'Earth, Wok & Fire at UConn', sourceUrl: EARTH_WOK_PAGE,
    },
  },
  {
    match: 'union street',
    photo: {
      src: 'https://dining.media.uconn.edu/wp-content/uploads/sites/125/2019/08/usmcover19.jpg',
      label: 'Union Street Market', alt: 'Union Street Market food court at UConn', sourceUrl: UNION_MARKET_PAGE,
    },
  },
  {
    match: 'coop',
    photo: {
      src: 'https://dining.media.uconn.edu/wp-content/uploads/sites/125/2025/08/20250820_162802832_iOS-scaled-e1755719390839.jpg',
      label: 'The Coop', alt: 'The Coop storefront at UConn', sourceUrl: COOP_PAGE,
    },
  },
  {
    match: 'sambazon',
    photo: {
      src: 'https://dining.media.uconn.edu/wp-content/uploads/sites/125/2025/01/SZ_Banner-Graphic-for-UConn-Website_013025-scaled.jpg',
      label: 'SAMBAZON Açaí Bowls', alt: 'SAMBAZON Açaí Bowls at UConn', sourceUrl: SAMBAZON_PAGE,
    },
  },
  {
    match: 'market cafe',
    photo: {
      src: 'https://dining.media.uconn.edu/wp-content/uploads/sites/125/2021/01/MarketCafe-1024x717.jpg',
      label: 'Market Café', alt: 'Market Café at UConn', sourceUrl: CAFE_PAGE,
    },
  },
];

export function diningPhotoFor(name: string): DiningPhoto {
  const normalized = name.toLowerCase();
  return VENUE_PHOTOS.find(({ match }) => normalized.includes(match))?.photo ?? CAMPUS_CAFE;
}
