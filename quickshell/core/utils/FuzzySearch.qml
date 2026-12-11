pragma Singleton
import QtQuick

QtObject {
    id: root

    function score(target, query) {
        if (!query) return 1
        if (!target) return 0

        const t = target.toLowerCase()
        const q = query.toLowerCase()
        if (q.length > t.length) return 0

        let qIdx = 0
        let totalScore = 0
        let streak = 0

        for (let i = 0; i < t.length && qIdx < q.length; i++) {
            if (t[i] === q[qIdx]) {
                if (i === 0 || t[i - 1] === " " || t[i - 1] === "-" || t[i - 1] === "_") {
                    totalScore += 10
                }
                streak++
                totalScore += streak * 5
                qIdx++
            } else {
                streak = 0
            }
        }

        return qIdx === q.length ? totalScore : 0
    }

    function filter(items, query, keySelector = item => item?.name ?? String(item)) {
        if (!items) return []
        const q = (query || "").trim()
        if (q === "") return Array.from(items)

        return Array.from(items)
            .map(item => {
                const key = keySelector(item)
                return { item: item, key: key, score: root.score(key, q) }
            })
            .filter(entry => entry.score > 0)
            .sort((a, b) => b.score - a.score || a.key.localeCompare(b.key))
            .map(entry => entry.item)
    }
}

