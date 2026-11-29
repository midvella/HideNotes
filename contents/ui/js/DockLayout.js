.pragma library

function fanDirection(direction) {
    return direction === "leftToRight" ? "leftToRight" : "rightToLeft"
}

function stickEdge(edge, legacyDirection) {
    if (edge === "left") {
        return "left"
    }
    return "right"
}

function horizontalSticks(edge) {
    return false
}

function idleDisplayMode(mode) {
    if (mode === "sticks" || mode === "hidden") {
        return mode
    }
    return "trafficLight"
}

function keepsFanVisible(mode) {
    return idleDisplayMode(mode) === "sticks"
}

function hidesDialogOnDeactivate(mode) {
    return !keepsFanVisible(mode)
}

function stickLayer(index, selected, hovered) {
    if (hovered) {
        return 300
    }
    if (selected) {
        return 200
    }
    return 100 - index
}

function stickLift(edge, selected, hovered) {
    const distance = hovered ? 8 : (selected ? 4 : 0)
    if (edge === "right") {
        return { x: -distance, y: 0 }
    }
    if (edge === "left") {
        return { x: distance, y: 0 }
    }
    if (edge === "top") {
        return { x: 0, y: distance }
    }
    return { x: 0, y: -distance }
}

function distributedTabPitch(containerLength, tabLength, count, inset) {
    if (count <= 1) {
        return 0
    }
    const available = Math.max(1, containerLength - 2 * inset - tabLength)
    return Math.max(1, Math.floor(available / (count - 1)))
}

function fixedNoteDimension(value, minimum, fallback) {
    const candidate = typeof value === "number" && isFinite(value) ? Math.round(value) : fallback
    return Math.max(minimum, candidate)
}

function stickHitLength(tabLength, pitch, index, count) {
    return index < count - 1 ? Math.min(tabLength, pitch) : tabLength
}

function dragTargetIndex(axis, containerLength, tabLength, count, inset, pitch, edge) {
    if (count <= 1 || pitch <= 0) {
        return 0
    }
    const centre = tabLength / 2
    const raw = edge === "bottom"
        ? (containerLength - inset - centre - axis) / pitch
        : (axis - inset - centre) / pitch
    return Math.max(0, Math.min(count - 1, Math.round(raw)))
}

function opensRightToLeft(direction) {
    return fanDirection(direction) === "rightToLeft"
}

function fanTabX(containerWidth, tabWidth, direction) {
    return opensRightToLeft(direction) ? containerWidth - tabWidth : 0
}

function horizontalTabY(containerHeight, tabHeight, edge) {
    return edge === "bottom" ? containerHeight - tabHeight : 0
}

function horizontalTabX(containerWidth, tabWidth, index, pitch, addLaneWidth, edge) {
    if (edge === "bottom") {
        return containerWidth - addLaneWidth - tabWidth - index * pitch
    }
    return addLaneWidth + index * pitch
}

function horizontalAddButtonX(containerWidth, buttonSize, edge) {
    return edge === "bottom" ? containerWidth - buttonSize - 4 : 4
}

function compactX(containerWidth, itemWidth, edge) {
    if (horizontalSticks(edge)) {
        return Math.round((containerWidth - itemWidth) / 2)
    }
    return edge === "right" ? containerWidth - itemWidth : 0
}

function compactY(containerHeight, itemHeight, edge) {
    if (horizontalSticks(edge)) {
        return edge === "bottom" ? containerHeight - itemHeight : 0
    }
    return Math.round((containerHeight - itemHeight) / 2)
}

function popupAnchorX(containerWidth, edge) {
    if (edge === "right") {
        return containerWidth
    }
    if (edge === "left") {
        return 0
    }
    return Math.round((containerWidth - 1) / 2)
}

function popupAnchorY(containerHeight, edge) {
    if (edge === "bottom") {
        return containerHeight
    }
    if (edge === "top") {
        return 0
    }
    return Math.round((containerHeight - 1) / 2)
}

function addButtonX(tabX, tabWidth, buttonSize, horizontal) {
    return horizontal ? 4 : tabX + Math.round((tabWidth - buttonSize) / 2)
}

function addButtonY(tabY, tabHeight, buttonSize, horizontal) {
    return horizontal ? tabY + Math.round((tabHeight - buttonSize) / 2) : 4
}

function dialogScreenPosition(screen, available, anchor, width, height, edge) {
    const left = Math.round(screen.x + available.x)
    const top = Math.round(screen.y + available.y)
    const right = Math.round(left + Math.max(0, available.width - width))
    const bottom = Math.round(top + Math.max(0, available.height - height))
    const clamp = function(value, low, high) {
        return Math.round(Math.max(low, Math.min(high, value)))
    }
    const horizontal = edge === "top" || edge === "bottom"
    return {
        x: horizontal ? clamp(anchor.x - width / 2, left, right)
                      : (edge === "left" ? left : right),
        y: horizontal ? (edge === "top" ? top : bottom)
                      : clamp(anchor.y - height / 2, top, bottom)
    }
}
