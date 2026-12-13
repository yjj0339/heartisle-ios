import Foundation

enum DailyPrompt {
    private static let generalPrompts = [
        "今天有什么小事，让你悄悄开心了一下？",
        "此刻身体的感觉是什么？紧绷，还是松弛？",
        "今天有没有一个瞬间，你想把它留住？",
        "最近一次真正放松，是在做什么？",
        "如果给今天起个名字，你会叫它什么？",
        "今天谁的一句话，留在了你心里？",
        "有没有什么担心，写下来会轻一点？",
        "今天的你，最需要被怎样对待？",
        "此刻窗外是什么样子？看一眼再回来。",
        "今天有没有好好吃饭、好好喝水？",
        "有没有一件小事，你其实做得不错？",
        "现在最想对自己说的一句话是什么？",
        "今天有什么声音，让你觉得安心？",
        "如果把今天的心情画成天气，会是什么？",
        "有没有一个人，你今天有点想念？",
        "今天有没有哪一刻，你为自己骄傲？",
        "最近有什么事，一直在心里打转？",
        "今天有没有一个小小的决定，做得很好？",
        "此刻，你最想感谢的一件小事是什么？",
        "如果把今天折成一只纸船，它会漂向哪里？",
        "今天有没有停下来，认真看过天空？",
        "有没有什么疲惫，是需要被承认的？",
        "今天哪个瞬间，你觉得「这样就好」？",
        "最近有什么期待，在悄悄发芽？",
        "如果今晚做个好梦，你希望梦见什么？",
        "今天有没有对自己太苛刻的地方？",
        "此刻手边的温度，是暖的还是凉的？",
        "今天有没有一句话，没说出口也没关系？",
        "有什么小习惯，最近一直在陪着你？",
        "如果把今天写成一行诗，会怎么写？",
    ]

    private static let gentlePrompts = [
        "此刻，呼吸三次——然后写你想到的第一件事。",
        "今天有没有一件小事，可以不那么完美？",
        "如果今天需要被原谅，你最想原谅自己什么？",
        "把一只手放在心口，这里现在是什么感觉？",
        "今天有没有哪怕一瞬间，感到一丝轻松？",
        "不用回答给任何人：此刻你需要什么？",
        "有没有一句话，你想听到，但今天没人说？",
        "允许自己今天只是「在」，不用「做」。",
    ]

    private static let savoringPrompts = [
        "今天最让你眼睛一亮的是哪一刻？想想细节。",
        "如果今天是一件礼物，你最喜欢的部分是什么？",
        "今天有没有什么人，让你觉得被看见？",
        "有一样今天让你笑出声的事吗？记下来。",
        "今天的你，做了什么让明天的你会感谢的事？",
        "如果你能永远留住今天的一个片段，会是几点的哪一秒？",
        "今天有没有一个念头，让你觉得「活着真好」？",
        "如果可以给今天的自己一个打分，你为什么打高那 0.5 分？",
    ]

    private static let reflectivePrompts = [
        "今天有没有一段沉默，你觉得挺好的？",
        "有没有一个念头，今天来了又走了？追一下看。",
        "今天你在哪里——不在手机里、不在计划里——真的在？",
        "如果能和今天的自己对坐喝杯茶，你会聊什么？",
        "有什么是今天的你做了，但昨天的你还做不到的？",
        "今天的「静」是什么样的？和昨天的有什么不一样？",
        "有没有一件事，你今天选择不做，却感觉很对？",
        "如果你的心是一片海，今天的水温是多少度？",
    ]

    private static func pool(for mood: Mood?) -> [String] {
        guard let mood else { return generalPrompts }
        switch mood {
        case .low, .anxious: return gentlePrompts
        case .joy, .energy: return savoringPrompts
        case .calm, .tired: return reflectivePrompts
        }
    }

    static func prompt(for date: Date, mood: Mood? = nil) -> String {
        let source = mood != nil ? pool(for: mood) : generalPrompts
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
        let year = Calendar.current.component(.year, from: date)
        return source[(day + year) % source.count]
    }

    static func prompt(for date: Date) -> String {
        prompt(for: date, mood: nil)
    }
}
