// RosaryModel.swift
// Shared between the main app target and the Widget Extension target.
// In Xcode -> File Inspector -> Target Membership: check BOTH targets.

import SwiftUI

// MARK: - Mystery

struct Mystery: Identifiable {
    let id = UUID()
    let number: String
    let title: String
    let virtue: String
    let body: [String]
    let prayer: String
}

// MARK: - Mystery Type

enum MysteryType: String, CaseIterable, Identifiable {
    case glorious
    case joyful
    case sorrowful
    case luminous
    case advent
    case christmas
    case stJoseph
    case adoration

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .glorious:  return "The Glorious Mysteries"
        case .joyful:    return "The Joyful Mysteries"
        case .sorrowful: return "The Sorrowful Mysteries"
        case .luminous:  return "The Luminous Mysteries"
        case .advent:    return "The Advent Mysteries"
        case .christmas: return "The Christmas Mysteries"
        case .stJoseph:  return "The St. Joseph Mysteries"
        case .adoration:  return "The Adoration Mysteries"
        }
    }

    var shortName: String {
        switch self {
        case .glorious:  return "Glorious"
        case .joyful:    return "Joyful"
        case .sorrowful: return "Sorrowful"
        case .luminous:  return "Luminous"
        case .advent:    return "Advent"
        case .christmas: return "Christmas"
        case .stJoseph:  return "St. Joseph"
        case .adoration:  return "Adoration"
        }
    }

    var subtitle: String {
        switch self {
        case .glorious:  return "Resurrection, Ascension, and Heavenly Glory"
        case .joyful:    return "The Incarnation and Early Life of Christ"
        case .sorrowful: return "The Passion and Death of Our Lord"
        case .luminous:  return "The Public Ministry of Christ"
        case .advent:    return "Waiting in Hope for the Coming of the Lord"
        case .christmas: return "The Nativity and Manifestation of Christ"
        case .stJoseph:  return "The Hidden Life of the Holy Family"
        case .adoration:  return "The Real Presence"
        }
    }

    var days: String {
        switch self {
        case .glorious:  return "Sunday / Wednesday"
        case .joyful:    return "Monday / Saturday"
        case .sorrowful: return "Tuesday / Friday"
        case .luminous:  return "Thursday"
        case .advent:    return "Sundays of Advent"
        case .christmas: return "Christmas Day"
        case .stJoseph:  return "Special Mystery"
        case .adoration:  return "Adoration Mystery"
        }
    }

    var accent: Color {
        switch self {
        case .glorious:  return Color(hex: "#a87dc2")
        case .joyful:    return Color(hex: "#4a9eda")
        case .sorrowful: return Color(hex: "#c0392b")
        case .luminous:  return Color(hex: "#d4af37")
        case .advent:    return Color(hex: "#e7676e")
        case .christmas: return Color(hex: "#00855e")
        case .stJoseph:  return Color(hex: "#3b7eae")
        case .adoration:  return Color(hex: "#f3e5ab")
        }
    }

    var mysteries: [Mystery] {
        switch self {
        case .glorious:  return Mystery.glorious
        case .joyful:    return Mystery.joyful
        case .sorrowful: return Mystery.sorrowful
        case .luminous:  return Mystery.luminous
        case .advent:    return Mystery.advent
        case .christmas: return Mystery.christmas
        case .stJoseph:  return Mystery.stJoseph
        case .adoration:  return Mystery.adoration
        }
    }
}

// MARK: - Day Logic

func todaysMysteryType(on today: Date = Date(), calendar: Calendar = .current) -> MysteryType {
    var gregorian = Calendar(identifier: .gregorian)
    gregorian.timeZone = calendar.timeZone
    let feastDate = gregorian.dateComponents([.month, .day], from: today)
    if (feastDate.month == 3 && feastDate.day == 19) || (feastDate.month == 5 && feastDate.day == 1) {
        return .stJoseph
    }

    let month = calendar.component(.month, from: today)
    let day   = calendar.component(.day,   from: today)
    if month == 12 && day == 25 {
        return .christmas
    }

    if isAdventSunday(date: today, calendar: calendar) {
        return .advent
    }

    let weekday = calendar.component(.weekday, from: today)
    switch weekday {
    case 1: return .glorious
    case 2: return .joyful
    case 3: return .sorrowful
    case 4: return .glorious
    case 5: return .luminous
    case 6: return .sorrowful
    case 7: return .joyful
    default: return .glorious
    }
}

private func isAdventSunday(date: Date, calendar: Calendar) -> Bool {
    guard calendar.component(.weekday, from: date) == 1 else { return false }
    let adventSundays = adventSundaysFor(year: calendar.component(.year, from: date),
                                         calendar: calendar)
    return adventSundays.contains { calendar.isDate($0, inSameDayAs: date) }
}

private func adventSundaysFor(year: Int, calendar: Calendar) -> [Date] {
    var components    = DateComponents()
    components.year   = year
    components.month  = 11
    components.day    = 30
    guard let nov30 = calendar.date(from: components) else { return [] }

    let weekday = calendar.component(.weekday, from: nov30)
    let daysToSunday: Int
    if weekday == 1 {
        daysToSunday = 0
    } else if weekday <= 4 {
        daysToSunday = -(weekday - 1)
    } else {
        daysToSunday = 8 - weekday
    }

    guard let firstAdvent = calendar.date(byAdding: .day, value: daysToSunday, to: nov30) else { return [] }

    return (0..<4).compactMap { week in
        calendar.date(byAdding: .weekOfYear, value: week, to: firstAdvent)
    }
}

// MARK: - Mystery Data

extension Mystery {

    // MARK: Glorious

    static let glorious: [Mystery] = [
        Mystery(
            number: "First",
            title: "The Resurrection",
            virtue: "Faith",
            body: [
                "Jesus did as he foretold, he rose from death, thus securing for us everlasting life in heaven with him and his father. An angel greets the women who went to visit him. He gives them this good news. They see him on their way to Galilee and he tells them to tell the disciples of his resurrection.",
                "I imagine the joy they feel when they see the one they love living again, the celebration of the disciples and Mary when they are able to touch him and talk to him."
            ],
            prayer: "I pray for faith that I too may one day be with Jesus in heaven."
        ),
        Mystery(
            number: "Second",
            title: "The Ascension",
            virtue: "Hope",
            body: [
                "As Jesus ascends to heaven he tells his followers to go and make disciples. He sends them to the world to share his story and he promises he will always be with them.",
                "I imagine their surprise to see him lifted into Heaven and their wonderment as all that occurred. I imagine them considering what will happen next and how they will do as he told them. They are filled with hope and maybe fear."
            ],
            prayer: "I pray for hope when I don’t know the way forward or when times seem dark."
        ),
        Mystery(
            number: "Third",
            title: "The Descent of the Holy Spirit",
            virtue: "Wisdom",
            body: [
                "The apostles and Mary are hiding in the upper room in fear of the future. When the Holy Spirit, the Advocate Jesus said he would send, comes to them, they are filled with the seven gifts of the Holy Spirit.",
                "These are the gifts they need to go out into the world and spread the Good News of the Gospel: wisdom, understanding, counsel, fortitude, knowledge, piety, and fear of the Lord. We receive these same gifts at our baptism and confirmation."
            ],
            prayer: "I pray that I can use these gifts to share the love of Jesus and the story of his Good News."
        ),
        Mystery(
            number: "Fourth",
            title: "The Assumption",
            virtue: "Devotion to Mary",
            body: [
                "Mary is taken to heaven to her rightful place with Jesus where she intercedes for us in prayer.",
                "I imagine her excitement at being with her son again, and her pleasure at being in heaven with God. "
            ],
            prayer: " I pray for her intercession and help in growing closer to Jesus, while asking her to help me love him more. She will keep pointing the way toward her son."
        ),
        Mystery(
            number: "Fifth",
            title: "The Coronation of Mary",
            virtue: "Eternal Happiness",
            body: [
                "Mary is the Queen of Heaven and Earth. She listened to God’s will and stayed true to his plan for her life. Mary suffered but her reward in heaven is great. She is our queen too, and if asked she will help us in all facets of our life.",
                "I imagine her lovingly looking down at us and her happiness at our requests for help."
            ],
            prayer: "I pray for her humility, patience, and trust."
        )
    ]

    // MARK: Joyful

    static let joyful: [Mystery] = [
        Mystery(
            number: "First",
            title: "The Annunciation",
            virtue: "Humility",
            body: [
                "Mary said *yes*. God was asking a great amount of her. She could face disapproval. Joseph could abandon her. She might not be believed. Mary risked a lot because she had faith in God’s goodness.",
                "I imagine her kneeling in wonderment at the angel Gabriel, his hands encompassing hers, his forehead pressed against hers as he tells her of God’s great plan. She whispers *\"Yes\"* knowing that her life is forever changed and possibly going to be much harder. She allows God’s will to be done and with that fiat the salvation of the world is set in motion.",            ],
            prayer: "I pray that I can put God’s will before my own."
        ),
        Mystery(
            number: "Second",
            title: "The Visitation",
            virtue: "Love of Neighbor",
            body: [
                "Newly pregnant, Mary walks several days to visit her cousin Elizabeth. Elizabeth greets her with great joy and Mary exclaims her Magnificat. While knowing that all will call her blessed, she spends several months serving Elizabeth.",
                "I imagine her performing the tasks of life so that Elizabeth, in her third trimester when the physical burden of pregnancy is greatest, can rest. Despite her own possible exhaustion and morning sickness, she serves her cousin.",
                "I imagine them at the end of the day sitting together and sharing their feelings about these two miraculous babies."
            ],
            prayer: "I pray that I can serve as Mary did."
        ),
        Mystery(
            number: "Third",
            title: "The Birth of Our Lord",
            virtue: "Poverty of Spirit / Detachment from Material Things",
            body: [
                "Mary and Joseph are far from home and she is about to give birth. They find nowhere to stay. Rather than panicking, they rely on God who leads them to a safe, warm place for his son’s birth.",
                "I imagine their worry but also their sense of calm. They know God cares for them and he will not abandon them on this holy journey. As the angels announce Jesus’ birth and the shepherds come to pay him homage, Mary and Joseph are surrounded by God’s love."
            ],
            prayer: "I pray for the grace to depend on God completely."
        ),
        Mystery(
            number: "Fourth",
            title: "The Presentation in the Temple",
            virtue: "Obedience",
            body: [
                "Mary and Joseph obey the law and bring their newborn son to the temple and offer a sacrifice. There they meet Simeon who has waited many years to meet the Messiah. I imagine Simeon gazing at Jesus. The Christ for whom he has waited has arrived just as God promised. He raises his eyes to heaven in thanks. He also warns Mary that her own heart will be pierced. She continues to trust God, not knowing what lies ahead."
            ],
            prayer: "I pray for trust in God’s plan and patience in waiting for it to unfold."
        ),
        Mystery(
            number: "Fifth",
            title: "Finding in the Temple",
            virtue: "Joy in Finding Jesus",
            body: [
                "After not knowing where he was for three days, Mary and Joseph find Jesus in the temple. I imagine the fear they felt when they realized Jesus was not with them as they returned from Jerusalem.",
                "I imagine how scared they felt as they looked for him and the increasing anxiety they experience as time passed. At last they find him in his Father’s home. What relief and joy. We look for Jesus too and we can always find him in church. He is there waiting for us."
            ],
            prayer: "I pray that I will find reasons to visit and speak to Jesus regularly."
        )
    ]

    // MARK: Sorrowful

    static let sorrowful: [Mystery] = [
        Mystery(
            number: "First",
            title: "The Agony in the Garden",
            virtue: "Conformity to God’s will",
            body: [
                "Jesus knows torture and death lie ahead and he prays that the cup will pass. He also prays God’s will be done. In his agony, he carries the weight of our sins so that we may be saved.",
                "I imagine the courage it took to give himself to God’s plan. We too suffer and while we may pray the suffering will end, we are given support from Our Lord to endure, as Jesus received strength from the angel in the garden."
            ],
            prayer: "I pray for the courage to conform to God’s will especially when it may be difficult."
        ),
        Mystery(
            number: "Second",
            title: "The Scourging at the Pillar",
            virtue: "Mortification / Forgiveness of Sins",
            body: [
                "Jesus is brutally tortured to near death. Scourging was more than mere beating; it involved using instruments to inflict the most pain and blood loss possible without actually killing. Jesus was beaten for our sins. His mother watched as her son’s blood spilled on the ground.",
                "I imagine the horror she felt watching her precious child be brutalized, and how hard it must have been to not run to his rescue."
            ],
            prayer: "I pray for forgiveness for my sins, the sins that contributed to the torture of my Lord."
        ),
        Mystery(
            number: "Third",
            title: "The Crowning with Thorns",
            virtue: "Moral Courage",
            body: [
                "Jesus is stripped, reclothed with a scarlet robe and crowned with thorns. He is mocked and spit upon by the soldiers. The people demand his crucifixion. Despite his innocence, he does not defend himself. He is strong in the face of hatred.",
                "I imagine his sadness at the people’s ignorance, his sorrow at their contempt."
            ],
            prayer: "I pray for courage to defend God’s truth and strength to withstand the criticism and hatred of others."
        ),
        Mystery(
            number: "Fourth",
            title: "The Carrying of the Cross",
            virtue: "Patience",
            body: [
                "Jesus’ humiliation continues as he carries the Cross he will be crucified on through the town and people continue to mock him.",
                "I imagine the pain of the heavy wood against his back, rubbing against the open wounds from the scourging, the hot sun on him, the thirst, and hunger.",
                "I imagine his grief at seeing Mary, knowing she is watching her son die. Jesus is patient in enduring this suffering for us."
            ],
            prayer: "I pray for more forgiveness, knowing my sins add to the weight of that Cross. I pray for patience in my own times of difficulty."
        ),
        Mystery(
            number: "Fifth",
            title: "The Crucifixion",
            virtue: "Salvation",
            body: [
                "Jesus arrives and is nailed to the cross. As he hangs, slowly dying, he is comforted by the presence of Mary, her sister, John and Mary Magdalene. Mary is strong. She has watched him suffer and now die and she never leaves him.",
                "I imagine her heartache. In his words to Mary, ***\"Woman, behold, your son”*** all of us are entrusted to her love.\""
            ],
            prayer: "I pray in thanksgiving for Christ’s suffering and sacrifice so that I may be saved."
        )
    ]

    // MARK: Luminous

    static let luminous: [Mystery] = [
        Mystery(
            number: "First",
            title: "The Baptism of Jesus",
            virtue: "Openness to the Holy Spirit",
            body: [
                "Though Jesus is without original sin, John baptizes him and God announces that Jesus is his son and he is pleased.",
                "I imagine standing in that cool river, feeling the water rush past me. The sounds of the crowd are muffled as my head goes below the surface.",
                "I imagine hearing God’s great voice proclaiming he is pleased with his son."
            ],
            prayer: "I desire God to be pleased with me too, and pray that I can accept the movement of the Holy Spirit in my life."
        ),
        Mystery(
            number: "Second",
            title: "The Wedding at Cana",
            virtue: "Jesus Through Mary",
            body: [
                "It is here Jesus’ public life is put into motion. I imagine Mary noticing that the wine is running out and hearing her ask Jesus for help, confident in his assistance. His respect for Mary is so high, he performs his first miracle at her request. Her command, *\"Do whatever he tells you\"* is for us too. The wine stewards listen and water is turned into wine. When we pray the Rosary she intercedes with her Son on our behalf."
            ],
            prayer: "I pray to grow closer to Jesus with Mary’s help."
        ),
        Mystery(
            number: "Third",
            title: "The Proclamation of the Kingdom",
            virtue: "Repentance",
            body: [
                "Jesus went about the land preaching the coming of the kingdom of heaven. He healed the sick and cast out demons.",
                "I imagine the awe of the people watching this man proclaim the importance of repenting of our sins as he healed people of their paralysis or leprosy. He preached about love and forgiveness.",
                "We too need healing and repentance."
            ],
            prayer: "I pray for the ability to be humbly and genuinely sorry for my sins against others and against the God who loves me and made me."
        ),
        Mystery(
            number: "Fourth",
            title: "The Transfiguration",
            virtue: "Desire for Holiness",
            body: [
                "Peter, James and John accompany Jesus up Mount Tabor where Jesus is transformed before them in glorious light and Moses and Elijah appear. Peter desires to build tents for them so they may stay. God again proclaims pleasure in Jesus, his beloved Son and tells them to listen to him.",
                "I imagine the disciples seeing Jesus with the prophets of the past and hearing God’s voice. They received a beautiful gift from God and comforting words from Jesus to not be afraid."
            ],
            prayer: "I pray for the desire to spend time with Christ thinking about his message and striving for holiness."
        ),
        Mystery(
            number: "Fifth",
            title: "The Institution of the Eucharist",
            virtue: "Eucharistic Adoration",
            body: [
                "Jesus gives us the greatest of gifts in his presence in the Eucharist — body, blood, soul and divinity.",
                "I imagine the disciples hearing these words of the New Covenant and the directive to do this in his remembrance. We reflect on this at every Mass as we genuflect before the tabernacle.",
                "We are also invited to visit Jesus in adoration. It takes great faith to believe in the Real Presence."
            ],
            prayer: "I pray for the grace to have that faith, to seek him in adoration and surrender myself humbly to his service."
        )
    ]

    // MARK: Advent

    static let advent: [Mystery] = [
        Mystery(
            number: "First",
            title: "Israel’s hope for a Messiah",
            virtue: "Patience",
            body: [
                "The prophet Isaiah foretells the coming of the Messiah, saying, *\"For a child is born to us, a son is given to us.\"* He will be called Wonder-Counselor, God-Hero, Father-Forever, Prince of Peace, and his kingdom will have no end. Long before Christ’s birth, God promises that a Savior will come to bring peace and salvation to his people.",
                "I imagine hearing these words and waiting with hope for the one God has promised. I imagine the quiet wonder of heaven entering the world not with power or earthly glory, but through the birth of a small and helpless child. No armies arrive. No throne is prepared. Instead, God comes in humility and peace. I imagine the stillness of that holy moment and the joy of knowing that God himself has come to dwell among us."
            ],
            prayer: "I pray for trust in God’s plan, patience as his will unfolds, and peace in knowing that Christ comes to us with humility and love."
        ),
        Mystery(
            number: "Second",
            title: "The Annunciation",
            virtue: "Humility",
            body: [
                "Mary said *yes*. God was asking a great amount of her. She could face disapproval. Joseph could abandon her. She might not be believed. Mary risked a lot because she had faith in God’s goodness.",
                "I imagine her kneeling in wonderment at the angel Gabriel, his hands encompassing hers, his forehead pressed against hers as he tells her of God’s great plan. She whispers *\"Yes\"* knowing that her life is forever changed and possibly going to be much harder. She allows God’s will to be done and with that fiat the salvation of the world is set in motion.",            ],
            prayer: "I pray that I can put God’s will before my own."
        ),
        Mystery(
            number: "Third",
            title: "The Annunciation to Zechariah",
            virtue: "Faith overcomes Doubt",
            body: [
                "The angel Gabriel appears to Zechariah while he is serving in the Temple and tells him that Elizabeth will bear a son named John. This child will be filled with the Holy Spirit and will prepare the way for the coming of the Lord. But Zechariah struggles to believe the angel’s message because he and Elizabeth are advanced in years. Because of his doubt, Gabriel tells him he will be unable to speak until God’s promise is fulfilled.",
                "I imagine the silence and awe inside the Temple as Zechariah stands before the angel. I imagine his confusion and disbelief, but also the wonder of realizing that God is speaking once again after so many years of silence. God has not forgotten his people. Even when nothing seems to be happening, he is preparing the fulfillment of his promises."
            ],
            prayer: "I pray that I may trust in God’s promises despite my own limitations and wait patiently for his plan to unfold in my life."
        ),
        Mystery(
            number: "Fourth",
            title: "The Annunciation to Saint Joseph",
            virtue: "Faith",
            body: [
                "Mary, who is engaged to Joseph, is found to be pregnant through the Holy Spirit before they live together as husband and wife. Joseph is a righteous and compassionate man. Though hurt and confused, he does not want to shame Mary publicly, so he decides to quietly end the engagement.",
                "An angel appears and tells him, *\"Behold, the virgin shall conceive and bear a son, and they shall name him Emmanuel, which means God is with us.\"*",
                "Morning comes. I imagine him going to Mary not with anger, but with peace. Quiet courage fills his actions. No grand speeches. No demand for recognition. Just simple obedience to the Will of God."
            ],
            prayer: "I pray that I may have faith in God's plan over my own, I may have the grace to have unwavering obedience, righteousness, and quiet faith in the face of confusion.",
        ),
        Mystery(
            number: "Fifth",
            title: "The Birth of Saint John the Baptist ",
            virtue: "Joy from Hopelessness",
            body: [
                "When Elizabeth gives birth to her son, her neighbors and relatives rejoice with her because they see the mercy God has shown. Everyone assumes the child will be named after his father, Zechariah, but Elizabeth says, *\"No. He will be called John.\"* When they question Zechariah, he writes on a tablet, *\"John is his name.\"* At that moment his speech returns, and he immediately begins praising God.",
                "I imagine the joy and amazement of everyone gathered there as Zechariah suddenly speaks after months of silence. I imagine Elizabeth holding her child with gratitude after so many years of waiting and disappointment. This child is part of something much greater than anyone can yet understand. God is preparing the way for the coming of Christ and fulfilling the promises he has made to his people."
            ],
            prayer: "I pray that I may trust in God’s promises."
        )
    ]

    // MARK: Christmas

    static let christmas: [Mystery] = [
        Mystery(
            number: "First",
            title: "Annunciation of Jesus birth to shepherds",
            virtue: "Humility",
            body: [
                "Shepherds are watching over their flocks in the fields at night when an angel of the Lord suddenly appears before them. The glory of God shines around them and they are filled with fear. The angel tells them not to be afraid because he brings good news of great joy for all people. In the city of David, a Savior has been born, Christ the Lord.",
                "Suddenly the sky is filled with a multitude of angels praising God and proclaiming, *\"Glory to God in the highest and on earth peace to those on whom his favor rests.\"* After finding Mary, Joseph, and the infant Jesus, the shepherds return glorifying and praising God for all they have seen and heard.",
                "I imagine the stillness of the night suddenly overcome by heavenly light and song. I imagine the shepherds trembling in fear and wonder as the angels appear before them. Though they are humble and ordinary men, God chooses them to first hear the news of Christ’s birth. I imagine their joy as they kneel before the newborn Savior and their amazement as they return praising God.",
            ],
            prayer: "pray that I may place God’s will before my own and respond with trust and praise when he calls me to follow him."
        ),
        Mystery(
            number: "Second",
            title: "Joseph and Mary named their newborn Jesus",
            virtue: "Obedience",
            body: [
                "Eight days after his birth, Jesus is circumcised according to the law and is given the name announced by the angel before he was conceived in Mary’s womb. Mary and Joseph faithfully follow God’s command, trusting in the mission and purpose already prepared for their son.",
                "I imagine Mary and Joseph looking upon the infant Jesus with love and wonder as they speak his holy name for the first time. I imagine the quiet moments of those early days as they cared for him while still not fully understanding all that God’s plan would require. Yet they continue forward with trust and obedience."
            ],
            prayer: "I pray for trust in God’s plan and patience in waiting for it to unfold."
        ),
        Mystery(
            number: "Third",
            title: "Adoration of the Magi",
            virtue: "Wisdom",
            body: [
                "When Jesus is born in Bethlehem, wise men from the east follow a star to Jerusalem seeking the newborn King of the Jews. Guided by the light God has given them, they journey far to find and worship the Christ child. Entering the house, they find Jesus with Mary his mother. They kneel before him in homage and offer gifts of gold, frankincense, and myrrh. After being warned in a dream not to return to Herod, they depart for their homeland by another way.",
                "I imagine the long journey of the Magi as they faithfully follow the star through uncertainty and distance. I imagine their wonder and joy when they finally see the child Jesus and kneel before him in worship. Though they are men of wisdom and importance, they humble themselves before a small child because they recognize the presence of God. I imagine Mary quietly watching as these travelers honor her son with precious gifts."
            ],
            prayer: "I pray that I may faithfully seek Christ as the Magi did and have the wisdom and courage to follow where God leads me."
        ),
        Mystery(
            number: "Fourth",
            title: "Holy Innocents",
            virtue: "Defense of the Vulnerable",
            body: [
                "When Herod realizes that the Magi have not returned to him, he becomes filled with anger and orders the death of all the young boys in Bethlehem and the surrounding area who are two years old and younger. In this great sorrow, the words of the prophet Jeremiah are fulfilled: *\"A voice was heard in Ramah, sobbing and loud lamentation; Rachel weeping for her children, and she would not be consoled, since they were no more.\"*",
                "Though they are only small children and cannot yet speak his name, the Holy Innocents bear witness to Christ through their suffering and death. They become the first martyrs, innocent lives lost because of the fear and evil in the heart of Herod.",
                "I imagine the grief and cries of the mothers and fathers as their children are taken from them. I imagine the fear that spread through Bethlehem and the sorrow carried by those families for the rest of their lives. Even at the beginning of Christ’s earthly life, suffering and evil are present in the world he has come to save."
            ],
            prayer: "I pray that I may remember the cost of sin and evil, protect the vulnerable and innocent, and trust that Christ remains present even in times of sorrow and suffering."
        ),
        Mystery(
            number: "Fifth",
            title: "Flight into Egypt",
            virtue: "Courage",
            body: [
                "After the Magi depart, an angel appears to Joseph in a dream and warns him to take Mary and Jesus and flee to Egypt because Herod seeks to destroy the child. In the middle of the night, Joseph rises without hesitation and leads his family away to safety. They remain in Egypt until Herod’s death, fulfilling the words spoken by the prophet, *\"Out of Egypt I called my son.\"*",
                "I imagine Joseph waking suddenly from sleep and immediately understanding the danger surrounding Jesus and Mary. I imagine the hurried preparations in the darkness as he gathers what little they have before beginning the long journey to Egypt. Though uncertain of what lies ahead, Joseph does not delay in obeying God’s command. I imagine Mary trusting Joseph as he leads and protects their family through fear and uncertainty."
            ],
            prayer: "I pray that St. Joseph will protect us as he protected Jesus and that I may trust God with courage and obedience when he calls me to act."
        )
    ]

    // MARK: St. Joseph

    static let stJoseph: [Mystery] = [
        Mystery(
            number: "First",
            title: "The Annunciation to Saint Joseph",
            virtue: "Faith",
            body: [
                "Mary, who is engaged to Joseph, is found to be pregnant through the Holy Spirit before they live together as husband and wife. Joseph is a righteous and compassionate man. Though hurt and confused, he does not want to shame Mary publicly, so he decides to quietly end the engagement.",
                "An angel appears and tells him, *\"Behold, the virgin shall conceive and bear a son, and they shall name him Emmanuel, which means God is with us.\"*",
                "Morning comes. I imagine him going to Mary not with anger, but with peace. Quiet courage fills his actions. No grand speeches. No demand for recognition. Just simple obedience to the Will of God."
            ],
            prayer: "I pray that I may have faith in God's plan over my own, I may have the grace to have unwavering obedience, righteousness, and quiet faith in the face of confusion.",
        ),
        Mystery(
            number: "Second",
            title: "The Birth of Our Lord",
            virtue: "Poverty of Spirit / Detachment from Material Things",
            body: [
                "Mary and Joseph are far from home and she is about to give birth. They find nowhere to stay. Rather than panicking, they rely on God who leads them to a safe, warm place for his son’s birth.",
                "I imagine their worry but also their sense of calm. They know God cares for them and he will not abandon them on this holy journey. As the angels announce Jesus’ birth and the shepherds come to pay him homage, Mary and Joseph are surrounded by God’s love."
            ],
            prayer: "I pray for the grace to depend on God completely."
        ),
        Mystery(
            number: "Third",
            title: "Flight into Egypt",
            virtue: "Courage",
            body: [
                "After the Magi depart, an angel appears to Joseph in a dream and warns him to take Mary and Jesus and flee to Egypt because Herod seeks to destroy the child. In the middle of the night, Joseph rises without hesitation and leads his family away to safety. They remain in Egypt until Herod’s death, fulfilling the words spoken by the prophet, *\"Out of Egypt I called my son.\"*",
                "I imagine Joseph waking suddenly from sleep and immediately understanding the danger surrounding Jesus and Mary. I imagine the hurried preparations in the darkness as he gathers what little they have before beginning the long journey to Egypt. Though uncertain of what lies ahead, Joseph does not delay in obeying God’s command. I imagine Mary trusting Joseph as he leads and protects their family through fear and uncertainty."
            ],
            prayer: "I pray that St. Joseph will protect us as he protected Jesus and that I may trust God with courage and obedience when he calls me to act."
        ),
        Mystery(
            number: "Fourth",
            title: "St. Joseph watches Jesus grow into manhood.",
            virtue: "Diligence and Perseverance",
            body: [
                "After finding Jesus in the Temple, Mary and Joseph return with him to Nazareth, where he lives in obedience to them. Mary keeps all these things in her heart as Jesus grows in wisdom, age, and favor before God and man.",
                "I imagine the quiet years in Nazareth as Mary and Joseph raise Jesus in their home. I imagine the ordinary moments they share together through work, prayer, and daily life. Though Jesus is the Son of God, he humbly obeys his parents and grows within their care and guidance. I imagine Mary reflecting silently on all that God is doing through her son even when much remains hidden from her understanding."
            ],
            prayer: "I may guide Hannah to live a holy and faithful life and help her grow in wisdom, love, and closeness to God."
        ),
        Mystery(
            number: "Fifth",
            title: "The Death of St. Joseph",
            virtue: "Grace of a Happy Death",
            body: [
                "Joseph has grown old after many years of quiet work and faithful service to God. His hands are worn from labor and age, yet Jesus remains beside him. Mary watches with both sorrow and peace as the earthly life of Joseph comes to its end.",
                "I imagine the stillness of that room filled not with fear, but with love and trust in God. I imagine Joseph looking upon Jesus, the child he protected and raised. After years of humble obedience and hidden sacrifice, Joseph rests peacefully in the presence of Jesus and Mary. He never preached to crowds, performed miracles, or sought recognition, yet his faithful and quiet life pleased God greatly. I imagine Jesus holding Joseph close as he entrusts his soul to the Father."
            ],
            prayer: "I pray for the grace of a holy and peaceful death surrounded by those I love and strengthened by faith in God’s mercy."
        )
    ]

// MARK: Adoration

static let adoration: [Mystery] = [
    Mystery(
        number: "First",
        title: "Passover",
        virtue: "Trust",
        body: [
            "During the time of slavery in Egypt, God sends Moses to lead the Israelites out of bondage and into the promised land. Moses tells the people to sacrifice an unblemished lamb and place its blood upon their doorposts so that the Lord will pass over their homes. He explains that this sacrifice will be remembered for generations as the moment God spared his people and delivered them from death.",
            "I imagine the fear and hope the Israelites must have felt that night as they trusted in God’s command and marked their homes with the blood of the lamb. I imagine families gathered together waiting for deliverance and praying for protection. Just as the blood of the lamb saved them from physical death, Jesus, the true Lamb of God, saves us from eternal death through his sacrifice."
        ],
        prayer: "I pray for the faith to trust in God’s protection even in times of fear and uncertainty.",
    ),
    Mystery(
        number: "Second",
        title: "Establishment of the Eucharist",
        virtue: "True Beleif in the Real Presence",
        body: [
            "Jesus gives us the greatest of gifts in his presence in the Eucharist—body, blood, soul and divinity. I imagine the disciples hearing these words of the New Covenant and the directive to do this in his remembrance. We reflect on this at every Mass as we genuflect before the tabernacle. We are also invited to visit Jesus in adoration. It takes great faith to believe in the Real Presence."
        ],
        prayer: "I pray for the grace to have that faith, to seek him in adoration and surrender myself humbly to his service."
    ),
    Mystery(
        number: "Third",
        title: "Eternal Life",
        virtue: "Faith",
        body: [
            "Jesus tells his disciples that whoever eats his flesh and drinks his blood will have eternal life. Many of his disciples struggle to understand these words, yet Jesus repeats them because he wants them to know that he is speaking the truth. He offers himself completely so that we may remain united with him and share in everlasting life.",
            "I imagine the disciples listening in confusion and wonder as Jesus speaks these difficult words. Some may have questioned how this could be possible while others trusted even without fully understanding.",
            "I imagine the great gift Jesus gives us in the Eucharist, offering his body and blood so that we may be spiritually nourished and drawn closer to him."
        ],
        prayer: "I pray for a deeper faith in Christ’s presence in the Eucharist and for the grace of eternal life with him in heaven."
    ),
    Mystery(
        number: "Fourth",
        title: "The Bread of Life",
        virtue: "Spiritual Nourishment",
        body: [
            "After feeding the crowd with the loaves and fishes, Jesus crosses the Sea of Galilee to Capernaum. When the people find him again, he tells them not to seek food that perishes, but the food that leads to eternal life. The crowd asks for signs so that they may believe, remembering how their ancestors were fed with manna in the wilderness. Jesus tells them that it is his Father who gives the true bread from heaven and then reveals to them, ***\"I am the bread of life; whoever comes to me will never hunger, and whoever believes in me will never thirst.\"***",
            
            "I imagine the disciples confusion as he speaks not of earthly bread but of something greater that can satisfy the soul forever. I imagine the disciples listening closely, trying to understand this mystery of the bread of life. Jesus reminds them, and us, that only he can truly fulfill the deepest hunger of the human heart."
        ],
        prayer: "I pray in thanksgiving that the Bread of Life will nourish my soul"
    ),
    Mystery(
        number: "Fifth",
        title: "The Road to Emmaus",
        virtue: "Spiritual Nourishment",
        body: [
            "On the road to Emmaus, two disciples walk together after the death of Jesus, filled with sadness and confusion over all that had happened in Jerusalem. Jesus comes alongside them, though they do not recognize him, and he explains how the scriptures foretold the suffering and resurrection of the Messiah. When they arrive at their destination, they invite him to stay with them. As he blesses and breaks the bread, their eyes are opened and they recognize him before he vanishes from their sight.",
            "I imagine the disappointment and grief the disciples carried as they walked along the road wondering if all their hope had been lost. I imagine Jesus listening patiently to their fears and gently helping them understand God’s plan. I imagine the comfort they felt as their hearts began to burn within them while he spoke. Then, in the breaking of the bread, they finally recognize him. I imagine their amazement and joy in realizing that Jesus had been walking beside them the entire time. Like the disciples on the road to Emmaus, we do not always recognize Jesus near us in difficult moments, yet he continues to guide and nourish us through his presence in the Eucharist. "
        ],
        prayer: " I pray for eyes that recognize Christ walking beside me each day and for a heart open to his presence."
    ),
]
}


// MARK: - St. Joseph Closing Prayer

let stjosephPrayer: String = """
To you, O Blessed Joseph, we come in our trials, and having asked the help of your most holy spouse, we confidently ask your patronage also. Through that sacred bond of charity which united you to the Immaculate Virgin Mother of God and through the fatherly love with which you embraced the Child Jesus, we humbly beg you to look graciously upon the beloved inheritance which Jesus Christ purchased by his blood, and to aid us in our necessities with your power and strength.

O most provident guardian of the Holy Family, defend the chosen children of Jesus Christ. Most beloved father, dispel the evil of falsehood and sin. Our most mighty protector, graciously assist us from heaven in our struggle with the powers of darkness. And just as you once saved the Child Jesus from mortal danger, so now defend God’s Holy Church from the snares of her enemies and from all adversity. Shield each one of us by your constant protection, so that, supported by your example and your help, we may be able to live a virtuous life, to die a holy death, and to obtain eternal happiness in heaven.
"""

// MARK: - Color Extensions

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255,
                            (int >> 8) * 17,
                            (int >> 4 & 0xF) * 17,
                            (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255,
                            int >> 16,
                            int >> 8 & 0xFF,
                            int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24,
                            int >> 16 & 0xFF,
                            int >> 8 & 0xFF,
                            int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red:     Double(r) / 255,
            green:   Double(g) / 255,
            blue:    Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    static let rosaryBg        = Color(red: 0.102, green: 0.102, blue: 0.102)
    static let rosaryElevated  = Color(red: 0.165, green: 0.165, blue: 0.165)
    static let rosaryCard      = Color(red: 0.145, green: 0.145, blue: 0.145)
    static let rosaryText      = Color(red: 0.925, green: 0.925, blue: 0.925)
    static let rosarySecondary = Color(red: 0.776, green: 0.776, blue: 0.776)
    static let rosaryMuted     = Color(red: 0.420, green: 0.420, blue: 0.420)
}
