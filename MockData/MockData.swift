import Foundation

/// Centralized, realistic mock data powering Today, Games, Apps, Arcade, Search, and App Detail.
/// All collections reference shared `AppItem` instances so `id` values remain consistent across tabs.
enum MockData {

    // MARK: - Apps (12: 9 Free/Cloud/Open + 3 Paid)

    static let lumina = AppItem(
        name: "Lumina",
        subtitle: "Raw Camera & Film Presets",
        developer: "Nordic Optics Labs",
        sectionType: .app,
        category: "Photo & Video",
        iconSymbol: "camera.aperture",
        iconStyle: .ocean,
        defaultAction: .get,
        hasInAppPurchases: true,
        rating: 4.9,
        ratingCountText: "142K",
        ageRating: "4+",
        chartRank: 1,
        sizeText: "118.4 MB",
        languageText: "+14 More",
        version: "4.6.2",
        whatsNew: "Added tactile shutter haptics for Camera Control, two new medium-format film emulsions, and faster ProRAW export directly to your Photos library.",
        description: "Lumina transforms your iPhone into a responsive manual camera built for photographers who care about natural color and subtle grain. Dial in shutter speed, ISO, and focus peaking with one-handed gestures while previewing handcrafted analog film profiles in real time. Shoot full 48MP ProRAW images and fine-tune highlights, shadows, and halation without leaving the viewfinder. Whether you are documenting quiet morning light or neon city streets, Lumina keeps every control effortlessly within reach.",
        screenshots: [
            ScreenshotMock(title: "True Manual Control", subtitle: "Tactile exposure, focus peaking & live histogram", theme: .ocean, sfSymbol: "dial.medium.fill"),
            ScreenshotMock(title: "Analog Film Lab", subtitle: "36 calibrated color & monochrome stock profiles", theme: .slate, sfSymbol: "film.stack.fill"),
            ScreenshotMock(title: "48MP ProRAW Pipeline", subtitle: "Zero over-sharpening with natural dynamic range", theme: .indigo, sfSymbol: "camera.filters"),
            ScreenshotMock(title: "Instant Darkroom Edits", subtitle: "Non-destructive curves, split toning & subtle grain", theme: .teal, sfSymbol: "slider.horizontal.3")
        ]
    )

    static let proStudio = AppItem(
        name: "ProStudio Vector & Photo Editor",
        subtitle: "Precision Layers, Curves & Pro Raw Tools",
        developer: "Atelier Creative Software",
        sectionType: .app,
        category: "Photo & Video",
        iconSymbol: "paintbrush.pointed.fill",
        iconStyle: .violet,
        defaultAction: .price("$4.99"),
        hasInAppPurchases: false,
        rating: 4.8,
        ratingCountText: "64.2K",
        ageRating: "4+",
        chartRank: 1,
        sizeText: "284.0 MB",
        languageText: "+18 More",
        version: "3.4.0",
        whatsNew: "Introducing live boolean vector groups, GPU-accelerated mesh gradients, and full Display P3 color profile export for SVG and PDF.",
        description: "ProStudio Vector & Photo Editor brings desktop-class illustration and non-destructive photo retouching into a fluid touch interface built specifically for iPhone. Combine crisp Bezier paths, typography masks, and multi-layer blending modes at a locked 120fps canvas refresh rate. Export print-ready PDFs, scalable SVGs, or layered PSD documents seamlessly across your devices via iCloud Drive. Pay once and unlock the entire creative suite with no subscriptions or hidden paywalls.",
        screenshots: [
            ScreenshotMock(title: "Fluid Vector Curves", subtitle: "Smart snapping & node handles built for touch", theme: .violet, sfSymbol: "scribble.variable"),
            ScreenshotMock(title: "Unlimited Smart Layers", subtitle: "Adjustment masks, blend modes & clipping groups", theme: .indigo, sfSymbol: "square.3.layers.3d"),
            ScreenshotMock(title: "Wide-Gamut Color", subtitle: "Display P3 palettes with live harmony suggestions", theme: .sunset, sfSymbol: "paintpalette.fill"),
            ScreenshotMock(title: "Pro Export Engine", subtitle: "SVG, PDF, PNG, and layered PSD in one tap", theme: .ocean, sfSymbol: "square.and.arrow.up.on.square.fill")
        ]
    )

    static let zenith = AppItem(
        name: "Zenith",
        subtitle: "Daily Habits & Deep Focus Timer",
        developer: "Stillwater Studio",
        sectionType: .app,
        category: "Productivity",
        iconSymbol: "checkmark.circle.fill",
        iconStyle: .emerald,
        defaultAction: .open,
        hasInAppPurchases: true,
        rating: 4.9,
        ratingCountText: "98.5K",
        ageRating: "4+",
        chartRank: 2,
        sizeText: "62.8 MB",
        languageText: "+12 More",
        version: "5.2.1",
        whatsNew: "Interactive Lock Screen widgets let you check off morning routines at a glance, plus new ambient rain soundscapes for Deep Focus sessions.",
        description: "Zenith pairs gentle habit tracking with a distraction-free Pomodoro timer so your daily goals turn into lasting momentum. Organize routines into Morning, Afternoon, and Evening rituals with flexible schedules that adapt when life gets busy. Live Activities keep your active focus sprint visible in the Dynamic Island while detailed weekly charts highlight your most consistent streaks. Designed around calm typography and crisp feedback, Zenith makes showing up every day feel genuinely rewarding.",
        screenshots: [
            ScreenshotMock(title: "Calm Daily Rituals", subtitle: "Flexible streaks that forgive rest days", theme: .emerald, sfSymbol: "sun.max.fill"),
            ScreenshotMock(title: "Deep Focus Sprints", subtitle: "Live Activity countdowns with ambient soundscapes", theme: .teal, sfSymbol: "timer"),
            ScreenshotMock(title: "Visual Consistency", subtitle: "Monthly heatmaps and gentle weekly reflections", theme: .forest, sfSymbol: "calendar.badge.checkmark")
        ]
    )

    static let ledgerFlow = AppItem(
        name: "LedgerFlow Personal Finance & Budget",
        subtitle: "Smart Cashflow, Subscriptions & Net Worth",
        developer: "Clearview Fintech Inc.",
        sectionType: .app,
        category: "Finance",
        iconSymbol: "chart.pie.fill",
        iconStyle: .forest,
        defaultAction: .get,
        hasInAppPurchases: true,
        rating: 4.7,
        ratingCountText: "51.4K",
        ageRating: "4+",
        chartRank: 3,
        sizeText: "94.2 MB",
        languageText: "EN",
        version: "2.9.4",
        whatsNew: "Automatic renewal alerts now notify you 3 days before recurring subscriptions bill, alongside a refreshed multi-currency travel mode.",
        description: "LedgerFlow Personal Finance & Budget gives you a crystal-clear snapshot of where your money goes without overwhelming spreadsheets. Track everyday spending across custom envelopes, spot forgotten subscriptions before they renew, and forecast your upcoming monthly bills automatically. All financial summaries stay private on your device with Face ID protection and encrypted iCloud sync. Build smarter saving habits with visual milestones tailored to your real income rhythm.",
        screenshots: [
            ScreenshotMock(title: "Monthly Cashflow", subtitle: "See income, bills, and safe-to-spend in seconds", theme: .forest, sfSymbol: "chart.bar.xaxis"),
            ScreenshotMock(title: "Subscription Radar", subtitle: "Timely reminders before trials and renewals hit", theme: .emerald, sfSymbol: "bell.badge.fill"),
            ScreenshotMock(title: "Goal Envelopes", subtitle: "Save for travel, upgrades, and rainy-day funds", theme: .slate, sfSymbol: "banknote.fill")
        ]
    )

    static let skycast = AppItem(
        name: "Skycast",
        subtitle: "Hyperlocal Radar & Live Air Quality",
        developer: "Atmosphere Weather Co.",
        sectionType: .app,
        category: "Travel",
        iconSymbol: "cloud.sun.rain.fill",
        iconStyle: .teal,
        defaultAction: .cloud,
        hasInAppPurchases: true,
        rating: 4.8,
        ratingCountText: "215K",
        ageRating: "4+",
        chartRank: 4,
        sizeText: "78.6 MB",
        languageText: "+20 More",
        version: "6.1.0",
        whatsNew: "High-resolution precipitation radar now animates smoothly up to 6 hours ahead, with new UV index and golden-hour cards for outdoor planners.",
        description: "Skycast delivers minute-by-minute precipitation forecasts backed by multi-model atmospheric data so you are never caught in a sudden downpour. Scrub across interactive wind, temperature, and air-quality layers with fluid map animations designed for quick one-thumb checks. Customize Home Screen widgets for commute alerts, sunrise photography windows, and pollen counts in every city you follow. Clean visual hierarchy turns complex meteorological data into answers you can read in a single glance.",
        screenshots: [
            ScreenshotMock(title: "Minute-by-Minute Rain", subtitle: "Hyperlocal storm tracking down to your street", theme: .teal, sfSymbol: "cloud.drizzle.fill"),
            ScreenshotMock(title: "Live Radar Maps", subtitle: "Smooth wind, cloud cover & temperature overlays", theme: .ocean, sfSymbol: "map.fill"),
            ScreenshotMock(title: "Air Quality & UV", subtitle: "Hourly AQI breakdown and golden-hour windows", theme: .amber, sfSymbol: "aqi.medium")
        ]
    )

    static let sonata = AppItem(
        name: "Sonata Hi-Fi Lossless Player",
        subtitle: "Spatial Audio, FLAC & Studio Equalizer",
        developer: "Harmonic Audio Works",
        sectionType: .app,
        category: "Music",
        iconSymbol: "waveform.circle.fill",
        iconStyle: .crimson,
        defaultAction: .price("$2.99"),
        hasInAppPurchases: false,
        rating: 4.9,
        ratingCountText: "39.8K",
        ageRating: "4+",
        chartRank: 2,
        sizeText: "54.1 MB",
        languageText: "+8 More",
        version: "2.3.5",
        whatsNew: "Added 10-band parametric EQ presets tuned for popular studio headphones and gapless album playback for high-resolution FLAC libraries.",
        description: "Sonata Hi-Fi Lossless Player is crafted for listeners who treasure full-resolution albums, liner notes, and pristine acoustic clarity. Play FLAC, ALAC, WAV, and DSD tracks stored locally or streamed from your personal cloud library with true gapless transitions. Shape your sound using a studio-grade parametric equalizer and save per-headphone profiles that activate automatically when you connect. With full-bleed artwork and fluid gesture navigation, Sonata turns listening back into an intentional ritual.",
        screenshots: [
            ScreenshotMock(title: "Bit-Perfect Playback", subtitle: "Up to 24-bit / 192kHz FLAC & ALAC decoding", theme: .crimson, sfSymbol: "hifispeaker.2.fill"),
            ScreenshotMock(title: "Parametric Studio EQ", subtitle: "Custom frequency curves saved per headphone", theme: .slate, sfSymbol: "slider.vertical.3"),
            ScreenshotMock(title: "Album-First Library", subtitle: "Rich credits, lyrics & seamless gapless queueing", theme: .sunset, sfSymbol: "music.note.list")
        ]
    )

    static let pulseVital = AppItem(
        name: "PulseVital Sleep & Recovery Tracker",
        subtitle: "HRV Insights, Readiness & Mindful Breathing",
        developer: "Kinetix Health Labs",
        sectionType: .app,
        category: "Health & Fitness",
        iconSymbol: "heart.text.square.fill",
        iconStyle: .sunset,
        defaultAction: .get,
        hasInAppPurchases: true,
        rating: 4.8,
        ratingCountText: "87.3K",
        ageRating: "12+",
        chartRank: 5,
        sizeText: "131.0 MB",
        languageText: "+11 More",
        version: "4.1.8",
        whatsNew: "New Morning Readiness briefing explains how sleep stages and training load interact, plus Apple Health workout intensity zones.",
        description: "PulseVital Sleep & Recovery Tracker connects securely with Apple Health to translate nightly heart rate variability and sleep architecture into a clear daily readiness score. Know when to push for a personal record and when to prioritize active recovery with plain-English coaching grounded in sports science. Guided breathwork sessions help lower resting stress before bed while long-term trend lines reveal how hydration, caffeine, and late workouts affect your sleep quality. Everything is processed privately with zero third-party data sharing.",
        screenshots: [
            ScreenshotMock(title: "Daily Readiness Score", subtitle: "Clear guidance built from HRV & resting pulse", theme: .sunset, sfSymbol: "waveform.path.ecg"),
            ScreenshotMock(title: "Sleep Stage Clarity", subtitle: "Deep, REM & consistency trends over 90 days", theme: .indigo, sfSymbol: "bed.double.fill"),
            ScreenshotMock(title: "Guided Recovery", subtitle: "3-minute box breathing & wind-down routines", theme: .crimson, sfSymbol: "lungs.fill")
        ]
    )

    static let draftboard = AppItem(
        name: "Draftboard",
        subtitle: "Markdown Notes, Canvases & Cloud Sync",
        developer: "Paperlight Systems",
        sectionType: .app,
        category: "Productivity",
        iconSymbol: "doc.text.magnifyingglass",
        iconStyle: .slate,
        defaultAction: .cloud,
        hasInAppPurchases: false,
        rating: 4.7,
        ratingCountText: "44.1K",
        ageRating: "4+",
        chartRank: 6,
        sizeText: "88.9 MB",
        languageText: "+9 More",
        version: "3.8.0",
        whatsNew: "Quick Capture now supports voice-to-Markdown transcripts, backlink previews, and instant full-text search across thousands of notes.",
        description: "Draftboard is a fast, keyboard-friendly workspace for writers, engineers, and researchers who want their ideas organized without friction. Capture fleeting thoughts in plain Markdown, link related concepts together with bidirectional references, and arrange project outlines on spatial whiteboards. Everything works completely offline and syncs instantaneously via iCloud with open standard file export whenever you need it. Focused typography and thoughtful Dark Mode contrast keep long writing sessions effortless on the eyes.",
        screenshots: [
            ScreenshotMock(title: "Distraction-Free Writing", subtitle: "Clean Markdown syntax with instant live preview", theme: .slate, sfSymbol: "text.alignleft"),
            ScreenshotMock(title: "Connected Knowledge", subtitle: "Backlinks, tags & lightning-fast full-text search", theme: .ocean, sfSymbol: "link.circle.fill"),
            ScreenshotMock(title: "Spatial Outlining", subtitle: "Pin notes, checklists & sketches on freeform boards", theme: .indigo, sfSymbol: "rectangle.3.group.fill")
        ]
    )

    static let nomadTrip = AppItem(
        name: "NomadTrip Flight & City Planner",
        subtitle: "Live Boarding Passes & Offline City Maps",
        developer: "Wayfarer Mobility",
        sectionType: .app,
        category: "Travel",
        iconSymbol: "airplane.departure",
        iconStyle: .ocean,
        defaultAction: .get,
        hasInAppPurchases: true,
        rating: 4.9,
        ratingCountText: "112K",
        ageRating: "4+",
        chartRank: 7,
        sizeText: "105.4 MB",
        languageText: "+16 More",
        version: "5.0.3",
        whatsNew: "Live Activities now show real-time gate changes, baggage carousel numbers, and terminal walking times right on your Lock Screen.",
        description: "NomadTrip Flight & City Planner turns chaotic travel itineraries into a calm timeline synced across every leg of your journey. Automatically import flight confirmations, track inbound aircraft delays before the airline announces them, and save curated neighborhood cafes for offline exploration. Share trip boards with friends so everyone sees hotel check-in codes and train platforms in one tap. Built for frequent flyers and weekend explorers alike.",
        screenshots: [
            ScreenshotMock(title: "Live Flight Radar", subtitle: "Gate alerts & baggage claim in Dynamic Island", theme: .ocean, sfSymbol: "airplane.circle.fill"),
            ScreenshotMock(title: "Offline City Guides", subtitle: "Curated neighborhoods & transit routes offline", theme: .teal, sfSymbol: "map.circle.fill"),
            ScreenshotMock(title: "Shared Itineraries", subtitle: "Collaborate on stays, dining & day plans", theme: .indigo, sfSymbol: "person.2.fill")
        ]
    )

    static let linguaSpark = AppItem(
        name: "LinguaSpark",
        subtitle: "Conversational Language & Pronunciation Coach",
        developer: "Polyglot Interactive",
        sectionType: .app,
        category: "Education",
        iconSymbol: "character.bubble.fill",
        iconStyle: .amber,
        defaultAction: .get,
        hasInAppPurchases: true,
        rating: 4.8,
        ratingCountText: "176K",
        ageRating: "4+",
        chartRank: 8,
        sizeText: "142.0 MB",
        languageText: "+24 More",
        version: "7.2.0",
        whatsNew: "Added 5-minute commuter audio dialogues in Japanese, Spanish, and French with real-time pitch and intonation feedback.",
        description: "LinguaSpark helps you speak a new language with confidence through realistic five-minute conversations instead of repetitive flashcards. Practice ordering coffee, navigating train stations, and debating films with adaptive voice coaching that gently refines your pronunciation. Bite-sized grammar notes appear only when you need them, while spaced-repetition listening sessions keep vocabulary fresh on your morning commute. Track fluency milestones across 18 languages at your own pace.",
        screenshots: [
            ScreenshotMock(title: "Real Conversations", subtitle: "Speak naturally with instant pronunciation feedback", theme: .amber, sfSymbol: "waveform.and.mic"),
            ScreenshotMock(title: "Commuter Audio", subtitle: "Hands-free 5-minute dialogues on the go", theme: .sunset, sfSymbol: "headphones.circle.fill"),
            ScreenshotMock(title: "Fluency Streaks", subtitle: "Daily goals tailored to your travel timeline", theme: .emerald, sfSymbol: "flame.fill")
        ]
    )

    static let circleChat = AppItem(
        name: "CircleSpace Private Messaging",
        subtitle: "Close-Friends Photo Journal & Voice Notes",
        developer: "Hearth Social Inc.",
        sectionType: .app,
        category: "Social",
        iconSymbol: "bubble.left.and.bubble.right.fill",
        iconStyle: .violet,
        defaultAction: .get,
        hasInAppPurchases: false,
        rating: 4.7,
        ratingCountText: "68.9K",
        ageRating: "12+",
        chartRank: 9,
        sizeText: "74.3 MB",
        languageText: "+10 More",
        version: "2.1.4",
        whatsNew: "Introducing Live Photo frames for shared albums and instant transcript summaries for long voice notes.",
        description: "CircleSpace Private Messaging is a quiet corner of the internet reserved strictly for your closest friends and family, free from algorithms, ads, and public follower counts. Share full-resolution photo rolls, swap spontaneous voice memos, and pin shared weekend plans inside encrypted group rooms. Clean chronologically ordered feeds ensure you never miss a moment from the people who actually matter. Designed from day one for privacy and genuine connection.",
        screenshots: [
            ScreenshotMock(title: "No Algorithms, Ever", subtitle: "Chronological updates from your inner circle", theme: .violet, sfSymbol: "person.3.sequence.fill"),
            ScreenshotMock(title: "Shared Photo Rolls", subtitle: "Full-resolution albums synced with friends", theme: .sunset, sfSymbol: "photo.stack.fill"),
            ScreenshotMock(title: "Crisp Voice Notes", subtitle: "Auto-transcribed audio messages on the go", theme: .ocean, sfSymbol: "mic.circle.fill")
        ]
    )

    static let atelierNotes = AppItem(
        name: "Atelier Sketch & PDF Annotator",
        subtitle: "Handwritten Journals & Infinite Paper",
        developer: "Inkwell Craft Studio",
        sectionType: .app,
        category: "Education",
        iconSymbol: "pencil.and.outline",
        iconStyle: .indigo,
        defaultAction: .price("$6.99"),
        hasInAppPurchases: false,
        rating: 4.9,
        ratingCountText: "31.5K",
        ageRating: "4+",
        chartRank: 3,
        sizeText: "164.2 MB",
        languageText: "+12 More",
        version: "4.0.1",
        whatsNew: "Added textured fountain pen ink physics, smart shape recognition, and instant handwriting search across imported PDF textbooks.",
        description: "Atelier Sketch & PDF Annotator recreates the tactile warmth of fine fountain pens on textured paper right inside your pocket. Mark up research PDFs, sketch architectural diagrams on an infinite grid, and convert messy meeting scribbles into crisp searchable text automatically. One-time purchase unlocks every brush, paper template, and iCloud sync feature forever with zero recurring fees. Built for students, designers, and visual thinkers.",
        screenshots: [
            ScreenshotMock(title: "Tactile Ink Engine", subtitle: "Fountain pens, highlighters & textured paper", theme: .indigo, sfSymbol: "pencil.tip.crop.circle.fill"),
            ScreenshotMock(title: "Pro PDF Markup", subtitle: "Annotate textbooks & export clean summaries", theme: .slate, sfSymbol: "doc.richtext.fill"),
            ScreenshotMock(title: "Search Handwriting", subtitle: "Find any scribbled note in milliseconds", theme: .ocean, sfSymbol: "magnifyingglass.circle.fill")
        ]
    )

    // MARK: - Games (12: 9 Free/Cloud/Open + 3 Paid)

    static let aetherfall = AppItem(
        name: "Aetherfall: Chronicles of the Shattered Sky",
        subtitle: "Open-World Action RPG",
        developer: "Starforge Interactive",
        sectionType: .game,
        category: "RPG",
        iconSymbol: "flame.fill",
        iconStyle: .indigo,
        defaultAction: .get,
        hasInAppPurchases: true,
        rating: 4.9,
        ratingCountText: "310K",
        ageRating: "12+",
        chartRank: 1,
        sizeText: "3.4 GB",
        languageText: "+15 More",
        version: "2.5.0",
        whatsNew: "Chapter IV: The Astral Citadel unlocks a new floating archipelago, dual-blade resonance combos, and co-op skyship raids for up to 4 players.",
        description: "Aetherfall: Chronicles of the Shattered Sky invites you to glide across sun-drenched floating islands and uncover the lost history of an ancient skybound civilization. Master fluid elemental combat tailored for touchscreens or Bluetooth controllers, swapping seamlessly between three party heroes mid-combo. Explore dynamic weather biomes, forge mythic relics, and team up with friends to challenge colossal storm guardians above the clouds. Powered by MetalFX upscaling, Aetherfall brings console-grade lighting and orchestral storytelling right to your iPhone.",
        screenshots: [
            ScreenshotMock(title: "Boundless Sky Islands", subtitle: "Glide across six handcrafted floating regions", theme: .indigo, sfSymbol: "cloud.sun.fill"),
            ScreenshotMock(title: "Elemental Combat", subtitle: "Chain aerial combos & switch heroes in real time", theme: .crimson, sfSymbol: "bolt.shield.fill"),
            ScreenshotMock(title: "Co-Op Boss Raids", subtitle: "Battle colossal guardians with up to 4 players", theme: .violet, sfSymbol: "person.3.fill"),
            ScreenshotMock(title: "Console Controller Ready", subtitle: "Customizable touch HUD & 60fps MetalFX graphics", theme: .ocean, sfSymbol: "gamecontroller.fill")
        ]
    )

    static let monolith = AppItem(
        name: "Monolith",
        subtitle: "Optical Illusion Architecture Puzzles",
        developer: "Kite & Compass Games",
        sectionType: .game,
        category: "Puzzle",
        iconSymbol: "cube.transparent.fill",
        iconStyle: .teal,
        defaultAction: .price("$3.99"),
        hasInAppPurchases: false,
        rating: 4.9,
        ratingCountText: "128K",
        ageRating: "4+",
        chartRank: 1,
        sizeText: "412.5 MB",
        languageText: "+16 More",
        version: "1.8.2",
        whatsNew: "Includes the bonus 'Echoing Courtyard' epilogue featuring 5 new impossible-geometry chapters and an interactive photo mode.",
        description: "Monolith is a serene architectural puzzle journey where rotating impossible staircases reveals hidden pathways across surreal sandstone sanctuaries. Every chapter introduces a fresh perspective mechanic, from shifting shadows to mirrored water, without a single word of tutorial clutter. Accompanied by a reactive cello and ambient synth score that evolves with every turn, each puzzle feels like solving a living sculpture. Play entirely offline with no ads, timers, or interruptions from start to finish.",
        screenshots: [
            ScreenshotMock(title: "Impossible Geometry", subtitle: "Twist perspective to bridge disconnected worlds", theme: .teal, sfSymbol: "cube.fill"),
            ScreenshotMock(title: "Handcrafted Chapters", subtitle: "24 sculptural monuments filled with quiet surprises", theme: .ocean, sfSymbol: "building.columns.fill"),
            ScreenshotMock(title: "Reactive Soundscape", subtitle: "Original orchestral audio best experienced on headphones", theme: .indigo, sfSymbol: "headphones")
        ]
    )

    static let apexDrift = AppItem(
        name: "Apex Drift: Midnight Street Racing",
        subtitle: "120fps Arcade Touge & Custom Builds",
        developer: "Redline Velocity Studio",
        sectionType: .game,
        category: "Racing",
        iconSymbol: "flag.checkered",
        iconStyle: .crimson,
        defaultAction: .open,
        hasInAppPurchases: true,
        rating: 4.7,
        ratingCountText: "184K",
        ageRating: "9+",
        chartRank: 2,
        sizeText: "1.9 GB",
        languageText: "+10 More",
        version: "3.1.4",
        whatsNew: "Season 7 introduces the rain-soaked Harbor Expressway circuit, 4 classic rotary coupes, and ghost-replay leaderboards with friends.",
        description: "Apex Drift: Midnight Street Racing combines razor-sharp arcade drift physics with deep garage customization across neon-lit mountain passes and coastal highways. Link seamless hairpins with responsive tilt or touch steering, triggering nitro slipstreams as rain reflections streak across the asphalt. Tune suspension geometry, exhaust acoustics, and bespoke liveries across more than 60 licensed and tribute performance cars. Compete in quick two-minute touge duels online or climb the solo championship offline anywhere.",
        screenshots: [
            ScreenshotMock(title: "Midnight Touge Runs", subtitle: "Carve wet mountain switchbacks at 120fps", theme: .crimson, sfSymbol: "road.lanes.curved.right"),
            ScreenshotMock(title: "Deep Garage Tuning", subtitle: "Aero kits, turbo maps & custom metallic paints", theme: .slate, sfSymbol: "wrench.and.screwdriver.fill"),
            ScreenshotMock(title: "Head-to-Head Duels", subtitle: "Real-time ghost battles & weekly drift clubs", theme: .sunset, sfSymbol: "trophy.fill")
        ]
    )

    static let solstice = AppItem(
        name: "Solstice",
        subtitle: "Hand-Painted Cozy Island Adventure",
        developer: "Lantern Grove Indie",
        sectionType: .game,
        category: "Indie",
        iconSymbol: "sun.horizon.fill",
        iconStyle: .amber,
        defaultAction: .price("$5.99"),
        hasInAppPurchases: false,
        rating: 4.8,
        ratingCountText: "29.6K",
        ageRating: "4+",
        chartRank: 2,
        sizeText: "785.0 MB",
        languageText: "+7 More",
        version: "1.4.0",
        whatsNew: "Autumn Harvest Festival update adds cozy lantern crafting, 12 new islander side stories, and seamless iCloud cross-save.",
        description: "Solstice drops you onto a sleepy lighthouse island where seasons shift gently and every neighbor has a story waiting over a warm cup of tea. Restore forgotten coastal trails, forage wildflowers, sail between tiny coves, and sketch rare seabirds in your illustrated field journal. There are no fail states or stressful countdowns, just warm watercolor visuals, tactile sound design, and heartfelt storytelling at your own pace. A complete premium indie adventure playable fully offline.",
        screenshots: [
            ScreenshotMock(title: "Living Watercolor World", subtitle: "Explore sunlit cliffs, tide pools & cedar forests", theme: .amber, sfSymbol: "sun.and.horizon.fill"),
            ScreenshotMock(title: "Heartfelt Characters", subtitle: "Befriend quirky islanders & restore the lighthouse", theme: .sunset, sfSymbol: "heart.fill"),
            ScreenshotMock(title: "Illustrated Journal", subtitle: "Collect sketches, recipes & coastal melodies", theme: .emerald, sfSymbol: "book.closed.fill")
        ]
    )

    static let ironBastion = AppItem(
        name: "Iron Bastion Tactics",
        subtitle: "Turn-Based Kingdom Defense & Strategy",
        developer: "Citadel Works",
        sectionType: .game,
        category: "Strategy",
        iconSymbol: "shield.lefthalf.filled",
        iconStyle: .slate,
        defaultAction: .cloud,
        hasInAppPurchases: true,
        rating: 4.6,
        ratingCountText: "76.2K",
        ageRating: "12+",
        chartRank: 3,
        sizeText: "642.8 MB",
        languageText: "+9 More",
        version: "4.0.2",
        whatsNew: "The Frostmarch expansion adds glacial terrain hazards, siege engineers, and a Daily Skirmish leaderboard with randomized maps.",
        description: "Iron Bastion Tactics distills grand medieval warfare into crisp, bite-sized tactical puzzles that play brilliantly in portrait or landscape mode. Position archers along high cliffs, fortify narrow river crossings, and outmaneuver invading warlords using smart terrain synergies rather than brute force. Every campaign island is procedurally remixed so no two defenses ever unfold the same way. Unlock specialized commanders and test your wits in endless survival mode even without an internet connection.",
        screenshots: [
            ScreenshotMock(title: "Smart Terrain Tactics", subtitle: "Use elevation, chokepoints & weather to prevail", theme: .slate, sfSymbol: "map.circle.fill"),
            ScreenshotMock(title: "Heroic Commanders", subtitle: "18 unique unit classes with branching upgrades", theme: .indigo, sfSymbol: "crown.fill"),
            ScreenshotMock(title: "Endless Skirmishes", subtitle: "Daily seeded challenges playable offline", theme: .forest, sfSymbol: "flag.2.crossed.fill")
        ]
    )

    static let neonOdyssey = AppItem(
        name: "Neon Odyssey",
        subtitle: "Rhythm Synthwave Sci-Fi Runner",
        developer: "Hyperbeam Collective",
        sectionType: .game,
        category: "Action",
        iconSymbol: "bolt.circle.fill",
        iconStyle: .violet,
        defaultAction: .get,
        hasInAppPurchases: false,
        rating: 4.8,
        ratingCountText: "53.9K",
        ageRating: "9+",
        chartRank: 4,
        sizeText: "328.4 MB",
        languageText: "EN",
        version: "2.0.1",
        whatsNew: "Added 6 exclusive synthwave tracks, custom beat-calibration for Bluetooth earbuds, and haptic pulse sync on every bass drop.",
        description: "Neon Odyssey fuses high-speed arcade dodging with an electrifying original synthwave soundtrack where every obstacle pulses directly on the beat. Swipe across glowing orbital ribbons, phase-shift through laser barriers, and build x8 score multipliers in hypnotic 120Hz motion. Each level is hand-choreographed around bespoke electronic tracks, turning tight reflexes into pure musical flow. Unlock Zen Mode for relaxed practice or push your instincts in Hyperdrive trials.",
        screenshots: [
            ScreenshotMock(title: "Move to the Beat", subtitle: "Obstacles and lighting react to every synth drop", theme: .violet, sfSymbol: "music.quarternote.3"),
            ScreenshotMock(title: "120Hz Orbital Flow", subtitle: "Razor-sharp swipe controls with haptic feedback", theme: .crimson, sfSymbol: "sparkles"),
            ScreenshotMock(title: "30 Curated Tracks", subtitle: "From chill midnight drives to Hyperdrive trials", theme: .ocean, sfSymbol: "waveform")
        ]
    )

    static let skywardRealms = AppItem(
        name: "Skyward Realms: Dragonfront",
        subtitle: "Real-Time Aerial Squad Arena",
        developer: "Cloudcrest Games",
        sectionType: .game,
        category: "Action",
        iconSymbol: "wind",
        iconStyle: .ocean,
        defaultAction: .get,
        hasInAppPurchases: true,
        rating: 4.8,
        ratingCountText: "145K",
        ageRating: "12+",
        chartRank: 5,
        sizeText: "1.6 GB",
        languageText: "+14 More",
        version: "1.9.0",
        whatsNew: "New Stormwing Dragon class, 3v3 Cloud Citadel arena, and 120Hz ProMotion performance mode.",
        description: "Skyward Realms: Dragonfront throws you into fast-paced 3-minute aerial skirmishes above shattered cloud citadels. Command nimble elemental riders, intercept rival airships, and coordinate team ultimates with responsive one-thumb flight controls. Customize wings, emblems, and elemental loadouts as you climb seasonal leagues with friends. Built for quick matches that pack console-level spectacle.",
        screenshots: [
            ScreenshotMock(title: "3-Minute Aerial Duels", subtitle: "High-speed 3v3 squad battles above the clouds", theme: .ocean, sfSymbol: "cloud.bolt.fill"),
            ScreenshotMock(title: "Elemental Riders", subtitle: "Unlock 16 heroes with distinct flight abilities", theme: .indigo, sfSymbol: "flame.circle.fill"),
            ScreenshotMock(title: "Squad Tournaments", subtitle: "Weekly guild rankings & spectator replays", theme: .teal, sfSymbol: "trophy.circle.fill")
        ]
    )

    static let voxelCraft = AppItem(
        name: "VoxelCraft Frontier",
        subtitle: "Sandbox World Builder & Survival",
        developer: "Blocksmith Labs",
        sectionType: .game,
        category: "Simulation",
        iconSymbol: "square.grid.3x3.fill",
        iconStyle: .forest,
        defaultAction: .get,
        hasInAppPurchases: true,
        rating: 4.7,
        ratingCountText: "260K",
        ageRating: "9+",
        chartRank: 6,
        sizeText: "512.0 MB",
        languageText: "+18 More",
        version: "6.4.2",
        whatsNew: "Coral Reef biome update introduces underwater glass domes, glowing kelp lanterns, and cross-platform realm invites.",
        description: "VoxelCraft Frontier gives you an infinite blocky wilderness to sculpt into sprawling castles, automated railroads, or cozy treetop villages. Gather rare ores underground, tame woodland companions, and invite up to 8 friends into persistent shared realms. Switch effortlessly between Survival adventures and unlimited Creative building whenever inspiration hits. Optimized for long battery life and smooth touch building.",
        screenshots: [
            ScreenshotMock(title: "Build Anything", subtitle: "Hundreds of textured blocks & lighting pieces", theme: .forest, sfSymbol: "hammer.fill"),
            ScreenshotMock(title: "Explore Biomes", subtitle: "Snowy peaks, coral reefs & glowing caverns", theme: .emerald, sfSymbol: "mountain.2.fill"),
            ScreenshotMock(title: "Co-Op Realms", subtitle: "Create together with up to 8 friends online", theme: .teal, sfSymbol: "person.3.fill")
        ]
    )

    static let starfleetCmd = AppItem(
        name: "Starfleet Horizon",
        subtitle: "Galactic Empire & Fleet Strategy",
        developer: "Nebula Forge Interactive",
        sectionType: .game,
        category: "Strategy",
        iconSymbol: "sparkles",
        iconStyle: .slate,
        defaultAction: .get,
        hasInAppPurchases: true,
        rating: 4.6,
        ratingCountText: "92.4K",
        ageRating: "12+",
        chartRank: 7,
        sizeText: "890.5 MB",
        languageText: "+11 More",
        version: "3.2.1",
        whatsNew: "Alliance Hyperlanes allow instant fleet reinforcement across contested star systems alongside redesigned tactical ship blueprints.",
        description: "Starfleet Horizon places you at the helm of an interstellar expedition charting uncharted nebulae and forging fragile alliances. Design modular cruisers, establish deep-space mining outposts, and outthink rival admirals in real-time tactical engagements. Every diplomatic treaty and trade route reshapes the living galaxy map across months-long seasons. Play solo story sectors or lead a 40-player alliance to galactic dominance.",
        screenshots: [
            ScreenshotMock(title: "Living Star Map", subtitle: "Chart hundreds of procedurally linked systems", theme: .slate, sfSymbol: "globe.americas.fill"),
            ScreenshotMock(title: "Modular Fleets", subtitle: "Customize shields, railguns & warp drives", theme: .indigo, sfSymbol: "cpu.fill"),
            ScreenshotMock(title: "Alliance Diplomacy", subtitle: "Forge trade pacts or contest border sectors", theme: .violet, sfSymbol: "flag.fill")
        ]
    )

    static let breezeCafe = AppItem(
        name: "Breeze Cafe: Match & Decor",
        subtitle: "Relaxing Seaside Bistro Puzzle",
        developer: "Sunbeam Casual",
        sectionType: .game,
        category: "Casual",
        iconSymbol: "cup.and.saucer.fill",
        iconStyle: .sunset,
        defaultAction: .get,
        hasInAppPurchases: true,
        rating: 4.8,
        ratingCountText: "198K",
        ageRating: "4+",
        chartRank: 8,
        sizeText: "245.0 MB",
        languageText: "+13 More",
        version: "2.8.0",
        whatsNew: "Summer Terrace event brings 60 new coastal match levels, espresso art collectibles, and Mediterranean patio decor.",
        description: "Breeze Cafe: Match & Decor blends satisfying tile-matching puzzles with the joy of renovating a sunlit cliffside coffee shop. Clear clever pastry boards to unlock hand-drawn furniture, potted olive trees, and vintage espresso machines while meeting charming seaside regulars. Play offline for two minutes or an entire afternoon with generous boosters and calming acoustic guitar loops. A cozy daily escape made for one-handed play.",
        screenshots: [
            ScreenshotMock(title: "Cozy Match Puzzles", subtitle: "Over 1,200 handcrafted boards playable offline", theme: .sunset, sfSymbol: "sparkles"),
            ScreenshotMock(title: "Design Your Bistro", subtitle: "Customize terraces, bakeries & seaside lounges", theme: .amber, sfSymbol: "house.fill"),
            ScreenshotMock(title: "Meet the Locals", subtitle: "Charming story chapters & seasonal festivals", theme: .emerald, sfSymbol: "heart.circle.fill")
        ]
    )

    static let driftLegends = AppItem(
        name: "Rally Horizon Turbo",
        subtitle: "Off-Road Dirt & Snow Championship",
        developer: "GravelTrack Studios",
        sectionType: .game,
        category: "Racing",
        iconSymbol: "speedometer",
        iconStyle: .amber,
        defaultAction: .cloud,
        hasInAppPurchases: true,
        rating: 4.7,
        ratingCountText: "67.8K",
        ageRating: "4+",
        chartRank: 9,
        sizeText: "1.1 GB",
        languageText: "+8 More",
        version: "2.4.5",
        whatsNew: "Added Scandinavian Snow Stage with dynamic tire tracks and full DualSense adaptive trigger support.",
        description: "Rally Horizon Turbo captures the raw thrill of sliding sideways down gravel canyons, alpine snowbanks, and muddy forest trails. Listen to your co-driver's pace notes as dynamic weather shifts grip levels mid-stage. Fine-tune differential locks, gear ratios, and suspension travel between runs to shave precious tenths off daily world leaderboard stages. Pure rally precision in your pocket.",
        screenshots: [
            ScreenshotMock(title: "Dynamic Surfaces", subtitle: "Gravel, tarmac & deep snow physics", theme: .amber, sfSymbol: "car.fill"),
            ScreenshotMock(title: "Co-Driver Pace Notes", subtitle: "Authentic rally callouts & split timers", theme: .crimson, sfSymbol: "stopwatch.fill"),
            ScreenshotMock(title: "Daily World Stages", subtitle: "Compete globally on fresh weather tracks", theme: .slate, sfSymbol: "globe")
        ]
    )

    static let chronosEcho = AppItem(
        name: "Chronos Echo",
        subtitle: "Time-Loop Sci-Fi Mystery Adventure",
        developer: "Pendulum Narrative",
        sectionType: .game,
        category: "RPG",
        iconSymbol: "hourglass",
        iconStyle: .violet,
        defaultAction: .price("$4.99"),
        hasInAppPurchases: false,
        rating: 4.9,
        ratingCountText: "41.2K",
        ageRating: "12+",
        chartRank: 3,
        sizeText: "920.0 MB",
        languageText: "+9 More",
        version: "1.2.0",
        whatsNew: "Director's Commentary mode and New Game+ timeline tracker now included for all players.",
        description: "Chronos Echo is an atmospheric sci-fi mystery where you have just twelve minutes aboard a drifting orbital observatory before time resets. Follow crew schedules, eavesdrop on encrypted logs, and carry knowledge across loops to alter fate and unlock hidden endings. Fully voice-acted with a haunting analog synthesizer score and zero in-app purchases. A gripping narrative thriller designed to be savored with headphones.",
        screenshots: [
            ScreenshotMock(title: "12-Minute Time Loops", subtitle: "Every clue reshapes the next timeline", theme: .violet, sfSymbol: "clock.arrow.2.circlepath"),
            ScreenshotMock(title: "Branching Mystery", subtitle: "Uncover 7 distinct endings aboard Station IX", theme: .indigo, sfSymbol: "magnifyingglass"),
            ScreenshotMock(title: "Complete Premium Story", subtitle: "Zero ads, full voice cast & offline play", theme: .slate, sfSymbol: "waveform")
        ]
    )

    // MARK: - Apple Arcade Exclusives (5: isArcade == true, Zero IAP)

    static let starlightArcade = AppItem(
        name: "Starlight Drifters+",
        subtitle: "Cozy Space Delivery & Ship Crafting",
        developer: "Moonbeam Arcade",
        sectionType: .game,
        category: "Indie",
        iconSymbol: "moon.stars.fill",
        iconStyle: .indigo,
        defaultAction: .get,
        hasInAppPurchases: false,
        isArcade: true,
        rating: 4.9,
        ratingCountText: "48.2K",
        ageRating: "4+",
        chartRank: 1,
        sizeText: "680.0 MB",
        languageText: "+15 More",
        version: "1.6.0",
        whatsNew: "Added the Comet Bazaar hub, 12 new cosmic pets for your cockpit, and seamless iCloud play across iPhone, iPad, and Mac.",
        description: "Starlight Drifters+ is an Apple Arcade exclusive where you pilot a charming pastel starship delivering parcels to quirky asteroid towns. Upgrade your tea kettle engine, decorate your cabin, and chart peaceful nebula shortcuts with zero ads or timers. Every update is included free with your Arcade subscription. Perfect for unwinding before bed.",
        screenshots: [
            ScreenshotMock(title: "Cozy Star Lanes", subtitle: "Deliver parcels across whimsical asteroid towns", theme: .indigo, sfSymbol: "sparkles"),
            ScreenshotMock(title: "Decorate Your Ship", subtitle: "Collect plants, rugs & cosmic companions", theme: .violet, sfSymbol: "lamp.table.fill"),
            ScreenshotMock(title: "Included with Arcade", subtitle: "Zero ads, zero microtransactions, play offline", theme: .ocean, sfSymbol: "gamecontroller.fill")
        ]
    )

    static let miniMetroPlus = AppItem(
        name: "Metro Grid+",
        subtitle: "Minimalist Subway Strategy Simulation",
        developer: "Transitline Collective",
        sectionType: .game,
        category: "Simulation",
        iconSymbol: "tram.fill",
        iconStyle: .teal,
        defaultAction: .open,
        hasInAppPurchases: false,
        isArcade: true,
        rating: 4.9,
        ratingCountText: "82.6K",
        ageRating: "4+",
        chartRank: 2,
        sizeText: "215.4 MB",
        languageText: "+20 More",
        version: "3.4.0",
        whatsNew: "Tokyo & Lisbon night-mode maps arrive with express shinkansen lines and daily challenge leaderboards.",
        description: "Metro Grid+ challenges you to design sleek, efficient subway maps for rapidly growing world cities. Draw colorful lines between newly appearing stations, manage bridges and carriages, and keep commuters flowing as rush hour intensifies. Clean geometric design and procedural ambient audio make every city feel like a kinetic work of art. Play offline anytime with Apple Arcade.",
        screenshots: [
            ScreenshotMock(title: "32 Iconic Cities", subtitle: "Build transit networks from London to Tokyo", theme: .teal, sfSymbol: "point.topleft.down.curvedto.point.bottomright.up"),
            ScreenshotMock(title: "Daily Commute Challenge", subtitle: "Compare your efficiency on global leaderboards", theme: .ocean, sfSymbol: "chart.line.uptrend.xyaxis"),
            ScreenshotMock(title: "Pure Minimalism", subtitle: "Crisp vector lines & reactive audio pulses", theme: .slate, sfSymbol: "waveform.path")
        ]
    )

    static let oceanhornChronicle = AppItem(
        name: "Tidebreaker Chronicles",
        subtitle: "Epic Island Action Adventure RPG",
        developer: "Coralforge Studios",
        sectionType: .game,
        category: "RPG",
        iconSymbol: "water.waves",
        iconStyle: .ocean,
        defaultAction: .get,
        hasInAppPurchases: false,
        isArcade: true,
        rating: 4.8,
        ratingCountText: "63.1K",
        ageRating: "9+",
        chartRank: 3,
        sizeText: "2.4 GB",
        languageText: "+14 More",
        version: "2.1.0",
        whatsNew: "The Sunken Spire dungeon adds 6 hours of new story quests, grappling hook puzzles, and boss rush mode.",
        description: "Tidebreaker Chronicles is a sweeping 3D action-adventure crafted exclusively for Apple Arcade. Sail across uncharted archipelagos, solve ancient temple mechanisms, and battle mechanical colossi with fluid sword-and-shield combat. Supports touch controls and wireless controllers with synchronized iCloud saves across all your Apple devices. A full console-caliber journey with no interruptions.",
        screenshots: [
            ScreenshotMock(title: "Sail the Archipelago", subtitle: "Discover hidden coves & ancient temples", theme: .ocean, sfSymbol: "sailboat.fill"),
            ScreenshotMock(title: "Colossal Boss Battles", subtitle: "Master parries, spells & grappling hooks", theme: .crimson, sfSymbol: "shield.fill"),
            ScreenshotMock(title: "Cross-Device Saves", subtitle: "Continue seamlessly on iPhone, iPad & Apple TV", theme: .indigo, sfSymbol: "icloud.fill")
        ]
    )

    static let velvetRhythm = AppItem(
        name: "Velvet Beat+",
        subtitle: "Lo-Fi Piano & Rhythm Arcade",
        developer: "Koto & Synth Studio",
        sectionType: .game,
        category: "Casual",
        iconSymbol: "music.note",
        iconStyle: .crimson,
        defaultAction: .get,
        hasInAppPurchases: false,
        isArcade: true,
        rating: 4.9,
        ratingCountText: "37.4K",
        ageRating: "4+",
        chartRank: 4,
        sizeText: "390.2 MB",
        languageText: "+10 More",
        version: "1.5.2",
        whatsNew: "Autumn Rain EP adds 10 chill lo-fi tracks and a new two-finger Chill Flow difficulty.",
        description: "Velvet Beat+ pairs expressive lo-fi jazz and indie electronic tracks with hypnotic visual tap ribbons. Unlock hand-illustrated vinyl sleeves as you master over 80 curated songs with ultra-low-latency touch response and subtle haptic ticks. No energy bars and no song paywalls: every album is unlocked from the start on Apple Arcade.",
        screenshots: [
            ScreenshotMock(title: "80+ Curated Tracks", subtitle: "Lo-fi jazz, city pop & ambient piano", theme: .crimson, sfSymbol: "opticaldisc.fill"),
            ScreenshotMock(title: "Tactile Rhythm Flow", subtitle: "Zero-latency touch & calibrated haptics", theme: .sunset, sfSymbol: "hand.tap.fill"),
            ScreenshotMock(title: "Illustrated Vinyls", subtitle: "Collect full-screen artwork for every album", theme: .violet, sfSymbol: "square.stack.fill")
        ]
    )

    static let tinyKingdomsPlus = AppItem(
        name: "Pocket Realms+",
        subtitle: "Minimalist Island Kingdom Builder",
        developer: "Acorn Strategy Works",
        sectionType: .game,
        category: "Strategy",
        iconSymbol: "crown.fill",
        iconStyle: .emerald,
        defaultAction: .cloud,
        hasInAppPurchases: false,
        isArcade: true,
        rating: 4.8,
        ratingCountText: "54.0K",
        ageRating: "9+",
        chartRank: 5,
        sizeText: "298.6 MB",
        languageText: "+12 More",
        version: "2.0.4",
        whatsNew: "Added Highland Castles biome, seasonal trade ships, and 1-tap undo for peaceful city planning.",
        description: "Pocket Realms+ lets you grow bustling miniature kingdoms on floating emerald islands in quick five-minute turns. Balance windmills, coastal harbors, and stone watchtowers as seasons roll across your tiny diorama. Play in relaxed Creative mode or test your planning skills in Strategic Expeditions, completely free of ads and in-app purchases on Apple Arcade.",
        screenshots: [
            ScreenshotMock(title: "Living Dioramas", subtitle: "Watch tiny villagers, mills & ships thrive", theme: .emerald, sfSymbol: "leaf.fill"),
            ScreenshotMock(title: "Smart Tile Synergies", subtitle: "Place farms, ports & towers for bonus yields", theme: .forest, sfSymbol: "hexagon.fill"),
            ScreenshotMock(title: "Play Anywhere Offline", subtitle: "Portrait one-handed strategy with iCloud sync", theme: .teal, sfSymbol: "hand.point.up.left.fill")
        ]
    )

    // MARK: - Complete Catalog (29 Items: 12 Apps + 12 Games + 5 Arcade Exclusives)

    static let allApps: [AppItem] = [
        // 12 Apps
        lumina, proStudio, zenith, ledgerFlow, skycast, sonata,
        pulseVital, draftboard, nomadTrip, linguaSpark, circleChat, atelierNotes,
        // 12 Games
        aetherfall, monolith, apexDrift, solstice, ironBastion, neonOdyssey,
        skywardRealms, voxelCraft, starfleetCmd, breezeCafe, driftLegends, chronosEcho,
        // 5 Arcade Exclusives
        starlightArcade, miniMetroPlus, oceanhornChronicle, velvetRhythm, tinyKingdomsPlus
    ]

    // MARK: - Today Tab Editorials (5 varied cards)

    static let todayEditorials: [EditorialItem] = [
        EditorialItem(
            eyebrow: "APP OF THE DAY",
            title: "Shoot Like Cinema on iPhone",
            subtitle: "Lumina brings tactile manual photography and film grain to every pocket.",
            style: .appOfTheDay,
            heroTheme: .ocean,
            heroSymbol: "camera.aperture",
            featuredApps: [lumina],
            storyBody: """
            Great mobile photography rarely happens by accident. It comes from slowing down just enough to notice how light falls across a street corner. Lumina strips away algorithmic clutter and puts shutter speed, exposure compensation, and film emulation right under your thumb.

            Built by a small team of optical engineers in Stockholm, Lumina's 48MP ProRAW pipeline preserves delicate highlight roll-off without artificial over-sharpening. Whether you're capturing quiet morning coffee or twilight reflections, every frame feels intentionally composed.
            """
        ),
        EditorialItem(
            eyebrow: "THE BASICS",
            title: "Essential Apps for Everyday Focus",
            subtitle: "Four thoughtfully crafted tools to focus deeply, write clearly, and create anywhere.",
            style: .collection,
            heroTheme: .emerald,
            heroSymbol: "sparkles.rectangle.stack.fill",
            featuredApps: [zenith, draftboard, ledgerFlow, proStudio],
            storyBody: """
            The best utility apps fade into the background and let your own work take center stage. From Zenith's calm daily focus sprints to Draftboard's lightning-fast Markdown library, every app in this handpicked collection respects your attention and shines in both Light and Dark Mode.

            Pair them with LedgerFlow for effortless monthly budgeting and ProStudio when inspiration strikes on the go. It is a compact toolkit ready for every part of your day.
            """
        ),
        EditorialItem(
            eyebrow: "GAME OF THE DAY",
            title: "Soar Above the Shattered Sky",
            subtitle: "Aetherfall pairs breathtaking floating islands with crisp elemental combat.",
            style: .appOfTheDay,
            heroTheme: .indigo,
            heroSymbol: "flame.fill",
            featuredApps: [aetherfall],
            storyBody: """
            From your very first leap off the Sunspire cliffs, Aetherfall makes exploration feel effortless. Thermal updrafts lift your glider over sunlit waterfalls while dynamic storm fronts roll in across the horizon in real time.

            On the ground, swapping seamlessly among three heroes unlocks kinetic elemental combos that feel just as crisp on touchscreen controls as they do on a wireless controller.
            """
        ),
        EditorialItem(
            eyebrow: "BEHIND THE SCENES",
            title: "How Optical Geometry Shaped Monolith",
            subtitle: "Inside Kite & Compass Games' meditative world of impossible staircases.",
            style: .story,
            heroTheme: .teal,
            heroSymbol: "cube.transparent.fill",
            featuredApps: [monolith],
            storyBody: """
            When designing Monolith, the artists at Kite & Compass Games began not with game engines, but with architectural sketches and folded paper models. Each courtyard had to feel calm and legible the instant it appeared on screen, even while defying everyday physics.

            By pairing subtle tactile haptics with a reactive cello soundtrack that swells whenever two ledges align, Monolith turns spatial problem-solving into an unhurried sensory retreat you can finish over a quiet weekend.
            """
        ),
        EditorialItem(
            eyebrow: "APPS WE LOVE RIGHT NOW",
            title: "Standout Picks for Travel, Sound & Wellness",
            subtitle: "Four editors' favorites elevating every part of your week.",
            style: .collection,
            heroTheme: .sunset,
            heroSymbol: "heart.fill",
            featuredApps: [nomadTrip, linguaSpark, sonata, pulseVital],
            storyBody: """
            Whether you are boarding an early morning flight with NomadTrip, practicing five-minute dialogues in LinguaSpark, or unwinding with lossless albums in Sonata, great software meets you wherever your week takes you.

            Finish your evening with PulseVital's gentle recovery insights to wake up refreshed and ready for tomorrow.
            """
        )
    ]

    // MARK: - Featured Banners (5 Apps, 5 Games, 4 Arcade)

    static let appsFeaturedBanners: [FeaturedBannerItem] = [
        FeaturedBannerItem(
            eyebrow: "MAJOR UPDATE",
            title: "ProStudio Vector & Photo Editor",
            subtitle: "Live boolean vectors & Display P3 export are here",
            theme: .violet,
            app: proStudio
        ),
        FeaturedBannerItem(
            eyebrow: "EDITOR'S CHOICE",
            title: "Lumina",
            subtitle: "Analog film emulsions meet 48MP ProRAW",
            theme: .ocean,
            app: lumina
        ),
        FeaturedBannerItem(
            eyebrow: "NEW SEASON",
            title: "PulseVital Sleep & Recovery Tracker",
            subtitle: "Wake up to clearer HRV & readiness briefings",
            theme: .sunset,
            app: pulseVital
        ),
        FeaturedBannerItem(
            eyebrow: "TRAVEL ESSENTIAL",
            title: "NomadTrip Flight & City Planner",
            subtitle: "Real-time gate alerts right in Dynamic Island",
            theme: .teal,
            app: nomadTrip
        ),
        FeaturedBannerItem(
            eyebrow: "LEARN FASTER",
            title: "LinguaSpark",
            subtitle: "Master real conversations in 5 minutes a day",
            theme: .amber,
            app: linguaSpark
        )
    ]

    static let gamesFeaturedBanners: [FeaturedBannerItem] = [
        FeaturedBannerItem(
            eyebrow: "NEW CHAPTER",
            title: "Aetherfall: Chronicles of the Shattered Sky",
            subtitle: "Explore the Astral Citadel with 4-player skyship raids",
            theme: .indigo,
            app: aetherfall
        ),
        FeaturedBannerItem(
            eyebrow: "LIMITED-TIME EVENT",
            title: "Apex Drift: Midnight Street Racing",
            subtitle: "Conquer the rain-soaked Harbor Expressway circuit",
            theme: .crimson,
            app: apexDrift
        ),
        FeaturedBannerItem(
            eyebrow: "INDIE SPOTLIGHT",
            title: "Solstice",
            subtitle: "Unwind on a hand-painted island during Harvest Festival",
            theme: .amber,
            app: solstice
        ),
        FeaturedBannerItem(
            eyebrow: "MAJOR EXPANSION",
            title: "Skyward Realms: Dragonfront",
            subtitle: "Soar into 3v3 Cloud Citadel battles at 120fps",
            theme: .ocean,
            app: skywardRealms
        ),
        FeaturedBannerItem(
            eyebrow: "CRITICS' PICK",
            title: "Chronos Echo",
            subtitle: "Solve a gripping 12-minute sci-fi time-loop mystery",
            theme: .violet,
            app: chronosEcho
        )
    ]

    static let arcadeFeaturedBanners: [FeaturedBannerItem] = [
        FeaturedBannerItem(
            eyebrow: "ARCADE EXCLUSIVE",
            title: "Starlight Drifters+",
            subtitle: "Chart cozy pastel star lanes with zero ads",
            theme: .indigo,
            app: starlightArcade
        ),
        FeaturedBannerItem(
            eyebrow: "NEW DUNGEON",
            title: "Tidebreaker Chronicles",
            subtitle: "Explore the Sunken Spire across iPhone & iPad",
            theme: .ocean,
            app: oceanhornChronicle
        ),
        FeaturedBannerItem(
            eyebrow: "EDITOR'S FAVORITE",
            title: "Metro Grid+",
            subtitle: "Tokyo & Lisbon night maps are now live",
            theme: .teal,
            app: miniMetroPlus
        ),
        FeaturedBannerItem(
            eyebrow: "CHILL RHYTHM",
            title: "Velvet Beat+",
            subtitle: "Autumn Rain EP brings 10 new lo-fi piano tracks",
            theme: .crimson,
            app: velvetRhythm
        )
    ]

    // MARK: - In-App Events (4 Apps + 4 Games)

    static let appInAppEvents: [InAppEventItem] = [
        InAppEventItem(
            badge: "HAPPENING NOW",
            title: "Autumn Film Roll Challenge",
            subtitle: "Capture golden-hour portraits with two limited medium-format stocks.",
            timeLabel: "Ends Friday",
            theme: .ocean,
            symbol: "camera.filters",
            app: lumina
        ),
        InAppEventItem(
            badge: "SPECIAL EVENT",
            title: "30-Day Deep Focus Reset",
            subtitle: "Join global morning sprints and unlock new rain soundscapes.",
            timeLabel: "Ends Sunday",
            theme: .emerald,
            symbol: "timer",
            app: zenith
        ),
        InAppEventItem(
            badge: "MAJOR UPDATE",
            title: "Display P3 Vector Workshop",
            subtitle: "Explore live boolean shapes with interactive starter templates.",
            timeLabel: "Now Available",
            theme: .violet,
            symbol: "scribble.variable",
            app: proStudio
        ),
        InAppEventItem(
            badge: "LIVE CHALLENGE",
            title: "Speak Japanese in 14 Days",
            subtitle: "Daily 5-minute Kyoto travel dialogues with pronunciation coaching.",
            timeLabel: "Ends Next Week",
            theme: .amber,
            symbol: "character.bubble.fill",
            app: linguaSpark
        )
    ]

    static let gameInAppEvents: [InAppEventItem] = [
        InAppEventItem(
            badge: "HAPPENING NOW",
            title: "Astral Citadel Sky Raid",
            subtitle: "Team up with 3 allies to defeat the Storm Warden for mythic gear.",
            timeLabel: "Ends Friday",
            theme: .indigo,
            symbol: "bolt.shield.fill",
            app: aetherfall
        ),
        InAppEventItem(
            badge: "SPECIAL EVENT",
            title: "Midnight Harbor Touge Cup",
            subtitle: "Set a wet-track drift record to earn the exclusive rotary coupe.",
            timeLabel: "Ends in 3 Days",
            theme: .crimson,
            symbol: "flag.checkered",
            app: apexDrift
        ),
        InAppEventItem(
            badge: "SEASONAL FESTIVAL",
            title: "Harvest Lantern Festival",
            subtitle: "Craft glowing coastal lanterns and unlock 12 cozy islander stories.",
            timeLabel: "Ends Sunday",
            theme: .amber,
            symbol: "sun.horizon.fill",
            app: solstice
        ),
        InAppEventItem(
            badge: "MAJOR UPDATE",
            title: "Coral Reef Frontier",
            subtitle: "Build underwater glass domes and discover glowing deep-sea caverns.",
            timeLabel: "Now Live",
            theme: .forest,
            symbol: "square.grid.3x3.fill",
            app: voxelCraft
        )
    ]

    // MARK: - Categories (8 App Categories + 8 Game Categories)

    static let appCategories: [AppCategoryItem] = [
        AppCategoryItem(name: "Giải Trí", iconSymbol: "popcorn.fill", color: .sunset, sectionType: .app),
        AppCategoryItem(name: "Mạng Xã Hội", iconSymbol: "bubble.left.and.bubble.right.fill", color: .crimson, sectionType: .app),
        AppCategoryItem(name: "Lối Sống", iconSymbol: "chair.lounge.fill", color: .amber, sectionType: .app),
        AppCategoryItem(name: "Hiệu Suất", iconSymbol: "checkmark.circle.fill", color: .emerald, sectionType: .app),
        AppCategoryItem(name: "Ảnh & Video", iconSymbol: "camera.fill", color: .ocean, sectionType: .app),
        AppCategoryItem(name: "Tài Chính", iconSymbol: "chart.pie.fill", color: .forest, sectionType: .app),
        AppCategoryItem(name: "Giáo Dục", iconSymbol: "graduationcap.fill", color: .violet, sectionType: .app),
        AppCategoryItem(name: "Sức Khoẻ", iconSymbol: "heart.fill", color: .teal, sectionType: .app)
    ]

    static let gameCategories: [AppCategoryItem] = [
        AppCategoryItem(name: "Hành Động", iconSymbol: "burst.fill", color: .sunset, sectionType: .game),
        AppCategoryItem(name: "Đua Xe", iconSymbol: "flag.checkered", color: .slate, sectionType: .game),
        AppCategoryItem(name: "Chiến Thuật", iconSymbol: "shield.lefthalf.filled", color: .crimson, sectionType: .game),
        AppCategoryItem(name: "Nhập Vai", iconSymbol: "flame.fill", color: .indigo, sectionType: .game),
        AppCategoryItem(name: "Giải Đố", iconSymbol: "puzzlepiece.extension.fill", color: .teal, sectionType: .game),
        AppCategoryItem(name: "Phiêu Lưu", iconSymbol: "map.fill", color: .amber, sectionType: .game),
        AppCategoryItem(name: "Mô Phỏng", iconSymbol: "cube.fill", color: .forest, sectionType: .game),
        AppCategoryItem(name: "Thể Thao", iconSymbol: "sportscourt.fill", color: .ocean, sectionType: .game)
    ]

    static let arcadeCategories: [AppCategoryItem] = [
        AppCategoryItem(name: "Chiến Thuật", iconSymbol: "shield.lefthalf.filled", color: .emerald, sectionType: .game),
        AppCategoryItem(name: "Hành Động", iconSymbol: "burst.fill", color: .sunset, sectionType: .game),
        AppCategoryItem(name: "Giải Đố", iconSymbol: "puzzlepiece.extension.fill", color: .ocean, sectionType: .game),
        AppCategoryItem(name: "Gia Đình", iconSymbol: "figure.2.and.child.holdinghands", color: .crimson, sectionType: .game),
        AppCategoryItem(name: "Thể Thao", iconSymbol: "sportscourt.fill", color: .indigo, sectionType: .game)
    ]

    // MARK: - Curated Collections & Charts

    /// Free/freemium apps ordered by chart rank (9 apps = 3 full 3-row columns).
    static var topFreeApps: [AppItem] {
        allApps
            .filter { $0.sectionType == .app && !isPaid($0) }
            .sorted { ($0.chartRank ?? .max) < ($1.chartRank ?? .max) }
    }

    /// Paid apps ordered by chart rank.
    static var topPaidApps: [AppItem] {
        allApps
            .filter { $0.sectionType == .app && isPaid($0) }
            .sorted { ($0.chartRank ?? .max) < ($1.chartRank ?? .max) }
    }

    /// Free/freemium non-Arcade games ordered by chart rank (9 games = 3 full 3-row columns).
    static var topFreeGames: [AppItem] {
        allApps
            .filter { $0.sectionType == .game && !$0.isArcade && !isPaid($0) }
            .sorted { ($0.chartRank ?? .max) < ($1.chartRank ?? .max) }
    }

    /// Paid games ordered by chart rank.
    static var topPaidGames: [AppItem] {
        allApps
            .filter { $0.sectionType == .game && !$0.isArcade && isPaid($0) }
            .sorted { ($0.chartRank ?? .max) < ($1.chartRank ?? .max) }
    }

    /// Apple Arcade exclusive games (`isArcade == true`).
    static var arcadeGames: [AppItem] {
        allApps
            .filter { $0.isArcade }
            .sorted { ($0.chartRank ?? .max) < ($1.chartRank ?? .max) }
    }

    /// Editors' Choice Apps (9 items for rich horizontal swiping).
    static var editorsChoiceApps: [AppItem] {
        [lumina, proStudio, zenith, skycast, sonata, nomadTrip, pulseVital, draftboard, atelierNotes]
    }

    /// Editors' Choice Games (9 items for rich horizontal swiping).
    static var editorsChoiceGames: [AppItem] {
        [aetherfall, monolith, solstice, chronosEcho, apexDrift, neonOdyssey, skywardRealms, voxelCraft, breezeCafe]
    }

    /// Convenience alias for general top games lists (non-Arcade + Arcade combined).
    static var topGames: [AppItem] {
        topFreeGames + topPaidGames
    }

    /// Handpicked essential apps for discovery sections.
    static var essentialApps: [AppItem] {
        editorsChoiceApps
    }

    /// Filters catalog items matching a specific category, with a section-type fallback so lists are always populated.
    static func apps(for category: AppCategoryItem) -> [AppItem] {
        if arcadeCategories.contains(where: { $0.name == category.name }) {
            return arcadeGames
        }
        let exact = allApps.filter {
            $0.sectionType == category.sectionType &&
            $0.category.caseInsensitiveCompare(category.name) == .orderedSame
        }
        let remainder = allApps.filter {
            $0.sectionType == category.sectionType &&
            !exact.contains($0)
        }
        return exact + remainder.prefix(max(0, 6 - exact.count))
    }

    /// Trending App Store search suggestions displayed on the Search tab.
    static let trendingSearchTerms: [String] = [
        "Photo Editor",
        "Offline Games",
        "Habit Tracker",
        "Budget Planner",
        "Cozy Indie RPG",
        "Lossless Music"
    ]

    private static func isPaid(_ app: AppItem) -> Bool {
        if case .price = app.defaultAction { return true }
        return false
    }
}
