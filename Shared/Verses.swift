import Foundation

/// Bible verses (King James Version, public domain), tagged by topic.
struct Verse: Identifiable, Hashable {
    let reference: String
    let text: String
    let topics: [Topic]
    var id: String { reference }
}

enum Topic: String, CaseIterable, Identifiable {
    case anxiety, peace, strength, gratitude, guidance, hope, love, rest, temptation, morning

    var id: String { rawValue }

    var title: String {
        switch self {
        case .anxiety: return "Anxiety"
        case .peace: return "Peace"
        case .strength: return "Strength"
        case .gratitude: return "Gratitude"
        case .guidance: return "Guidance"
        case .hope: return "Hope"
        case .love: return "Love"
        case .rest: return "Rest"
        case .temptation: return "Focus"
        case .morning: return "Morning"
        }
    }

    /// Topics people can pick when praying (morning is used for the devotional).
    static var pickable: [Topic] { allCases.filter { $0 != .morning } }

    var reflection: String {
        switch self {
        case .anxiety: return "What are you carrying right now that you can hand to God?"
        case .peace: return "Where do you need God's peace in your day?"
        case .strength: return "What feels too heavy to do on your own today?"
        case .gratitude: return "Name one gift from God you noticed today."
        case .guidance: return "What decision would you like God to guide?"
        case .hope: return "What are you hoping for that you can trust God with?"
        case .love: return "Who could you show God's love to today?"
        case .rest: return "What would it look like to rest in God right now?"
        case .temptation: return "What are you reaching for, and what do you really need?"
        case .morning: return "What do you want to give to God at the start of this day?"
        }
    }
}

enum VerseLibrary {
    static let all: [Verse] = [
        Verse(reference: "Psalm 46:10", text: "Be still, and know that I am God.", topics: [.peace, .rest, .temptation]),
        Verse(reference: "Philippians 4:6", text: "Be careful for nothing; but in every thing by prayer and supplication with thanksgiving let your requests be made known unto God.", topics: [.anxiety, .gratitude]),
        Verse(reference: "Philippians 4:7", text: "And the peace of God, which passeth all understanding, shall keep your hearts and minds through Christ Jesus.", topics: [.peace, .anxiety]),
        Verse(reference: "Philippians 4:13", text: "I can do all things through Christ which strengtheneth me.", topics: [.strength]),
        Verse(reference: "Matthew 6:33", text: "But seek ye first the kingdom of God, and his righteousness; and all these things shall be added unto you.", topics: [.guidance, .temptation, .morning]),
        Verse(reference: "Matthew 6:34", text: "Take therefore no thought for the morrow: for the morrow shall take thought for the things of itself. Sufficient unto the day is the evil thereof.", topics: [.anxiety]),
        Verse(reference: "Matthew 11:28", text: "Come unto me, all ye that labour and are heavy laden, and I will give you rest.", topics: [.rest, .anxiety]),
        Verse(reference: "Isaiah 40:31", text: "But they that wait upon the LORD shall renew their strength; they shall mount up with wings as eagles; they shall run, and not be weary; and they shall walk, and not faint.", topics: [.strength, .hope]),
        Verse(reference: "Isaiah 41:10", text: "Fear thou not; for I am with thee: be not dismayed; for I am thy God: I will strengthen thee; yea, I will help thee; yea, I will uphold thee with the right hand of my righteousness.", topics: [.anxiety, .strength]),
        Verse(reference: "Isaiah 26:3", text: "Thou wilt keep him in perfect peace, whose mind is stayed on thee: because he trusteth in thee.", topics: [.peace, .temptation]),
        Verse(reference: "Proverbs 3:5–6", text: "Trust in the LORD with all thine heart; and lean not unto thine own understanding. In all thy ways acknowledge him, and he shall direct thy paths.", topics: [.guidance]),
        Verse(reference: "Psalm 23:1", text: "The LORD is my shepherd; I shall not want.", topics: [.peace, .rest]),
        Verse(reference: "Psalm 23:4", text: "Yea, though I walk through the valley of the shadow of death, I will fear no evil: for thou art with me; thy rod and thy staff they comfort me.", topics: [.anxiety, .hope]),
        Verse(reference: "Psalm 118:24", text: "This is the day which the LORD hath made; we will rejoice and be glad in it.", topics: [.gratitude, .morning]),
        Verse(reference: "Lamentations 3:22–23", text: "It is of the LORD's mercies that we are not consumed, because his compassions fail not. They are new every morning: great is thy faithfulness.", topics: [.morning, .hope]),
        Verse(reference: "Psalm 5:3", text: "My voice shalt thou hear in the morning, O LORD; in the morning will I direct my prayer unto thee, and will look up.", topics: [.morning]),
        Verse(reference: "Psalm 143:8", text: "Cause me to hear thy lovingkindness in the morning; for in thee do I trust: cause me to know the way wherein I should walk; for I lift up my soul unto thee.", topics: [.morning, .guidance]),
        Verse(reference: "Mark 1:35", text: "And in the morning, rising up a great while before day, he went out, and departed into a solitary place, and there prayed.", topics: [.morning]),
        Verse(reference: "1 Thessalonians 5:16–18", text: "Rejoice evermore. Pray without ceasing. In every thing give thanks: for this is the will of God in Christ Jesus concerning you.", topics: [.gratitude]),
        Verse(reference: "Psalm 107:1", text: "O give thanks unto the LORD, for he is good: for his mercy endureth for ever.", topics: [.gratitude]),
        Verse(reference: "James 1:17", text: "Every good gift and every perfect gift is from above, and cometh down from the Father of lights, with whom is no variableness, neither shadow of turning.", topics: [.gratitude]),
        Verse(reference: "1 Peter 5:7", text: "Casting all your care upon him; for he careth for you.", topics: [.anxiety]),
        Verse(reference: "John 14:27", text: "Peace I leave with you, my peace I give unto you: not as the world giveth, give I unto you. Let not your heart be troubled, neither let it be afraid.", topics: [.peace, .anxiety]),
        Verse(reference: "John 16:33", text: "These things I have spoken unto you, that in me ye might have peace. In the world ye shall have tribulation: but be of good cheer; I have overcome the world.", topics: [.peace, .hope]),
        Verse(reference: "Romans 8:28", text: "And we know that all things work together for good to them that love God, to them who are the called according to his purpose.", topics: [.hope]),
        Verse(reference: "Romans 15:13", text: "Now the God of hope fill you with all joy and peace in believing, that ye may abound in hope, through the power of the Holy Ghost.", topics: [.hope, .peace]),
        Verse(reference: "Jeremiah 29:11", text: "For I know the thoughts that I think toward you, saith the LORD, thoughts of peace, and not of evil, to give you an expected end.", topics: [.hope, .guidance]),
        Verse(reference: "Joshua 1:9", text: "Have not I commanded thee? Be strong and of a good courage; be not afraid, neither be thou dismayed: for the LORD thy God is with thee whithersoever thou goest.", topics: [.strength, .anxiety]),
        Verse(reference: "2 Corinthians 12:9", text: "And he said unto me, My grace is sufficient for thee: for my strength is made perfect in weakness.", topics: [.strength]),
        Verse(reference: "Psalm 28:7", text: "The LORD is my strength and my shield; my heart trusted in him, and I am helped: therefore my heart greatly rejoiceth; and with my song will I praise him.", topics: [.strength, .gratitude]),
        Verse(reference: "1 Corinthians 10:13", text: "There hath no temptation taken you but such as is common to man: but God is faithful, who will not suffer you to be tempted above that ye are able; but will with the temptation also make a way to escape, that ye may be able to bear it.", topics: [.temptation]),
        Verse(reference: "James 4:7", text: "Submit yourselves therefore to God. Resist the devil, and he will flee from you.", topics: [.temptation]),
        Verse(reference: "James 4:8", text: "Draw nigh to God, and he will draw nigh to you.", topics: [.temptation, .peace, .morning]),
        Verse(reference: "Romans 12:2", text: "And be not conformed to this world: but be ye transformed by the renewing of your mind, that ye may prove what is that good, and acceptable, and perfect, will of God.", topics: [.temptation, .guidance]),
        Verse(reference: "Colossians 3:2", text: "Set your affection on things above, not on things on the earth.", topics: [.temptation]),
        Verse(reference: "Philippians 4:8", text: "Finally, brethren, whatsoever things are true, whatsoever things are honest, whatsoever things are just, whatsoever things are pure, whatsoever things are lovely, whatsoever things are of good report; if there be any virtue, and if there be any praise, think on these things.", topics: [.temptation, .peace]),
        Verse(reference: "Ephesians 5:15–16", text: "See then that ye walk circumspectly, not as fools, but as wise, Redeeming the time, because the days are evil.", topics: [.temptation, .guidance]),
        Verse(reference: "Psalm 90:12", text: "So teach us to number our days, that we may apply our hearts unto wisdom.", topics: [.guidance, .temptation]),
        Verse(reference: "Psalm 119:105", text: "Thy word is a lamp unto my feet, and a light unto my path.", topics: [.guidance]),
        Verse(reference: "Psalm 32:8", text: "I will instruct thee and teach thee in the way which thou shalt go: I will guide thee with mine eye.", topics: [.guidance]),
        Verse(reference: "James 1:5", text: "If any of you lack wisdom, let him ask of God, that giveth to all men liberally, and upbraideth not; and it shall be given him.", topics: [.guidance]),
        Verse(reference: "Micah 6:8", text: "He hath shewed thee, O man, what is good; and what doth the LORD require of thee, but to do justly, and to love mercy, and to walk humbly with thy God?", topics: [.guidance, .love]),
        Verse(reference: "Psalm 16:11", text: "Thou wilt shew me the path of life: in thy presence is fulness of joy; at thy right hand there are pleasures for evermore.", topics: [.guidance, .gratitude]),
        Verse(reference: "1 John 4:19", text: "We love him, because he first loved us.", topics: [.love]),
        Verse(reference: "John 3:16", text: "For God so loved the world, that he gave his only begotten Son, that whosoever believeth in him should not perish, but have everlasting life.", topics: [.love, .hope]),
        Verse(reference: "Romans 8:38–39", text: "For I am persuaded, that neither death, nor life, nor angels, nor principalities, nor powers, nor things present, nor things to come, Nor height, nor depth, nor any other creature, shall be able to separate us from the love of God, which is in Christ Jesus our Lord.", topics: [.love, .hope]),
        Verse(reference: "1 John 4:18", text: "There is no fear in love; but perfect love casteth out fear: because fear hath torment. He that feareth is not made perfect in love.", topics: [.love, .anxiety]),
        Verse(reference: "Zephaniah 3:17", text: "The LORD thy God in the midst of thee is mighty; he will save, he will rejoice over thee with joy; he will rest in his love, he will joy over thee with singing.", topics: [.love]),
        Verse(reference: "Psalm 139:14", text: "I will praise thee; for I am fearfully and wonderfully made: marvellous are thy works; and that my soul knoweth right well.", topics: [.love, .gratitude]),
        Verse(reference: "Galatians 5:22–23", text: "But the fruit of the Spirit is love, joy, peace, longsuffering, gentleness, goodness, faith, Meekness, temperance: against such there is no law.", topics: [.love, .temptation]),
        Verse(reference: "Psalm 4:8", text: "I will both lay me down in peace, and sleep: for thou, LORD, only makest me dwell in safety.", topics: [.rest, .peace]),
        Verse(reference: "Psalm 62:1", text: "Truly my soul waiteth upon God: from him cometh my salvation.", topics: [.rest]),
        Verse(reference: "Psalm 37:7", text: "Rest in the LORD, and wait patiently for him.", topics: [.rest]),
        Verse(reference: "Psalm 55:22", text: "Cast thy burden upon the LORD, and he shall sustain thee: he shall never suffer the righteous to be moved.", topics: [.anxiety, .rest]),
        Verse(reference: "Psalm 56:3", text: "What time I am afraid, I will trust in thee.", topics: [.anxiety]),
        Verse(reference: "Psalm 34:18", text: "The LORD is nigh unto them that are of a broken heart; and saveth such as be of a contrite spirit.", topics: [.hope]),
        Verse(reference: "Hebrews 11:1", text: "Now faith is the substance of things hoped for, the evidence of things not seen.", topics: [.hope]),
        Verse(reference: "Revelation 21:4", text: "And God shall wipe away all tears from their eyes; and there shall be no more death, neither sorrow, nor crying, neither shall there be any more pain: for the former things are passed away.", topics: [.hope]),
        Verse(reference: "Psalm 19:14", text: "Let the words of my mouth, and the meditation of my heart, be acceptable in thy sight, O LORD, my strength, and my redeemer.", topics: [.peace, .morning]),
        Verse(reference: "Nehemiah 8:10", text: "For the joy of the LORD is your strength.", topics: [.strength, .gratitude]),
    ]

    static func verses(for topic: Topic) -> [Verse] {
        all.filter { $0.topics.contains(topic) }
    }

    /// A random verse, optionally from one topic, avoiding the one shown last time.
    static func random(topic: Topic? = nil, excluding: Verse? = nil) -> Verse {
        let pool = (topic.map { verses(for: $0) } ?? all).filter { $0 != excluding }
        return pool.randomElement() ?? all[0]
    }

    /// Changes every 20 minutes, so the pause screen feels fresh but stays stable while it's showing.
    static func verseForNow() -> Verse {
        let slot = Int(Date().timeIntervalSince1970 / 1200)
        let shortOnes = all.filter { $0.text.count <= 140 }
        return shortOnes[slot % shortOnes.count]
    }

    /// The same verse all day, for the devotional.
    static func morningVerse(for date: Date = Date()) -> Verse {
        let pool = verses(for: .morning) + verses(for: .peace)
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        return pool[day % pool.count]
    }
}
