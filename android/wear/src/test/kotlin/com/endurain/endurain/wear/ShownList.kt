package com.endurain.endurain.wear

import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.SemanticsNodeInteraction
import androidx.compose.ui.test.hasScrollToNodeAction
import androidx.compose.ui.test.junit4.ComposeTestRule
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.performScrollToIndex
import androidx.compose.ui.test.performSemanticsAction

private val verticalList =
    hasScrollToNodeAction() and SemanticsMatcher.keyIsDefined(SemanticsProperties.VerticalScrollAxisRange)

/** The vertical list on the screen; a pager also holds the lists of the pages beside it. */
internal fun ComposeTestRule.shownList(): SemanticsNodeInteraction {
    val screen = onRoot().fetchSemanticsNode().boundsInRoot
    val lists = onAllNodes(verticalList)
    val shown = lists.fetchSemanticsNodes().indexOfFirst { it.boundsInRoot.left >= screen.left && it.boundsInRoot.right <= screen.right }
    return lists[shown]
}

/** Scrolls the list as far up as it goes; scrolling to its first item would stop short when that is taller than the screen. */
internal fun SemanticsNodeInteraction.scrollToTop() {
    performScrollToIndex(0)
    performSemanticsAction(SemanticsActions.ScrollBy) { it(0f, -SCREENS_AWAY) }
}

/** Scrolls the list as far down as it goes. */
internal fun SemanticsNodeInteraction.scrollToEnd() {
    performScrollToIndex(fetchSemanticsNode().config[SemanticsProperties.CollectionInfo].rowCount - 1)
    performSemanticsAction(SemanticsActions.ScrollBy) { it(0f, SCREENS_AWAY) }
}

private const val SCREENS_AWAY = 5_000f
