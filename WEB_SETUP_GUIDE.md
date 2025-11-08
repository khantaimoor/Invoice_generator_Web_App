# Flutter Web Configuration Guide

## 🌐 Converting Invoice Generator to Web App

### Changes Made:
1. ✅ Platform detection utilities
2. ✅ Web-compatible file picker
3. ✅ Web-compatible PDF service
4. ✅ SEO meta tags in index.html
5. ✅ Responsive web layout
6. ✅ PWA support

### Setup Instructions:

1. **Enable Web Support** (if not already enabled)
```bash
flutter config --enable-web
flutter create . --platforms=web
```

2. **Install/Update Dependencies**
```bash
flutter pub get
```

3. **Run on Web**
```bash
flutter run -d chrome
```

4. **Build for Production**
```bash
flutter build web --release
```

### Deployment Options:

#### Option 1: Firebase Hosting (Recommended)
```bash
npm install -g firebase-tools
firebase login
firebase init hosting
firebase deploy
```

#### Option 2: Netlify
- Drag and drop `build/web` folder to Netlify

#### Option 3: GitHub Pages
- Push `build/web` to gh-pages branch

#### Option 4: Vercel
- Connect GitHub repo to Vercel
- Set build command: `flutter build web`
- Set output directory: `build/web`

### SEO Features Added:
- ✅ Meta tags for search engines
- ✅ Open Graph tags for social sharing
- ✅ Twitter Card support
- ✅ Structured data (JSON-LD)
- ✅ Sitemap.xml
- ✅ Robots.txt
- ✅ Canonical URLs
- ✅ Mobile-friendly viewport

### Performance Optimizations:
- ✅ CanvasKit renderer for better graphics
- ✅ Lazy loading images
- ✅ Compressed assets
- ✅ Service worker for offline support

### URLs:
- Development: http://localhost:PORT
- Production: Your custom domain

