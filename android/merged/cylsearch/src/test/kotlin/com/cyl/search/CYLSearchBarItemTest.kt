package com.cyl.search

import android.app.Activity
import android.graphics.Color
import android.graphics.drawable.ColorDrawable
import android.net.Uri
import android.view.View
import android.widget.FrameLayout
import com.cyl.classifymenu.CYLControlState
import com.cyl.classifymenu.CYLTagButton
import com.cyl.tabbar.cylBadge
import com.cyl.tabbar.cylBadgeBackgroundColor
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * docs/search-bar-view.md, "Mimicking the tab bar's FlatDesign item-appending API": the field stays, the camera, a
 * divider and the Search button are items appended after the text (iOS
 * `testSearchBarItemsAreAppendedLikeFlatDesignTabBarItems`).
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchBarItemTest {

    private val activity: Activity = Robolectric.buildActivity(Activity::class.java).setup().get()

    /**
     * The items' CYLTagButton is CYLTabBarController's CYLAnimatedItemView (docs/animated-icon-component.md): a file
     * whose library is not in the app (no Lottie in the core) shows the static image, the component's placeholder only
     * without one, and a text item never grows an icon (iOS `testSearchBarItemsFollowTheAnimatedItemDisplayPriority`).
     */
    @Test
    fun itemsFollowTheAnimatedItemDisplayPriority() {
        val file = java.io.File.createTempFile("cyl-bar-item", ".json").apply { writeText("{\"v\":\"5.7.0\",\"layers\":[]}") }
        val image = ColorDrawable(Color.RED).apply { setBounds(0, 0, 20, 20) }
        val withImage = CYLSearchBarItem.iconItem(image, "Camera", null)
        withImage.animationURL = Uri.fromFile(file)
        val withImageView = withImage.itemView(activity)
        assertNull("no animation library in the core", withImageView.animationView)
        assertSame("the static image wins over the placeholder", image, withImageView.imageView.drawable)
        assertEquals("Camera", withImageView.contentDescription?.toString())

        val withoutImage = CYLSearchBarItem.iconItem(null, "Camera", null)
        withoutImage.animationURL = Uri.fromFile(file)
        val withoutImageView = withoutImage.itemView(activity)
        if (com.cyl.animateditem.CYLAnimatedItemView.defaultPlaceholderImage(activity) != null) {
            org.junit.Assert.assertNotNull("no static image: the component's placeholder", withoutImageView.imageView.drawable)
        }
        withoutImageView.playAnimation()

        val text = CYLSearchBarItem.textItem("Search", null)
        assertNull("a text item without an icon shows no placeholder", text.itemView(activity).imageView.drawable)
        file.delete()
    }

    @Test
    fun itemsAreAppendedLikeFlatDesignTabBarItems() {
        val root = FrameLayout(activity)
        activity.setContentView(root)
        val bar = CYLSearchBarView(activity)
        root.addView(bar, FrameLayout.LayoutParams(1080, FrameLayout.LayoutParams.WRAP_CONTENT))
        val selected = mutableListOf<CYLSearchBarItem>()
        bar.delegate = object : CYLSearchBarViewDelegate {
            override fun searchBarViewDidSelectItem(searchBarView: CYLSearchBarView, item: CYLSearchBarItem) {
                selected.add(item)
            }
        }
        var cameraTaps = 0
        val camera = CYLSearchBarItem.iconItem(ColorDrawable(Color.BLACK), "Camera") { cameraTaps += 1 }
        val divider = CYLSearchBarItem.divider()
        val search = CYLSearchBarItem.textItem("Search", null)
        assertEquals(-1, camera.index)
        assertFalse(bar.hasItem(CYLSearchBarItemStyle.Text))
        bar.addItem(camera)
        bar.addItem(search)
        bar.insertItem(divider, 1)
        assertEquals(listOf(camera, divider, search), bar.items)
        assertEquals(2, search.index)
        assertSame(bar, camera.searchBarView)
        assertTrue(bar.hasItem(CYLSearchBarItemStyle.Text))
        assertEquals(3, bar.itemViews.size)
        assertSame(camera, (bar.itemViews[0] as CYLSearchBarItemButton).item)
        assertSame(camera.itemView, camera.actualBadgeSuperView())

        // Layout: in order after the text, inside the field; a square 36 dp camera; TalkBack skips the divider.
        root.measure(View.MeasureSpec.makeMeasureSpec(1080, View.MeasureSpec.EXACTLY), View.MeasureSpec.makeMeasureSpec(400, View.MeasureSpec.AT_MOST))
        root.layout(0, 0, 1080, 400)
        val cameraView = bar.itemViews[0]
        val dividerView = bar.itemViews[1]
        val searchView = bar.itemViews[2]
        fun windowX(view: View): Int = IntArray(2).also { view.getLocationInWindow(it) }[0]
        assertTrue(windowX(bar.textField) + bar.textField.width <= windowX(cameraView))
        assertTrue(windowX(cameraView) + cameraView.width <= windowX(dividerView))
        assertTrue(windowX(dividerView) + dividerView.width <= windowX(searchView))
        assertTrue(windowX(searchView) + searchView.width <= windowX(bar.fieldView) + bar.fieldView.width)
        val density = activity.resources.displayMetrics.density
        // A plain icon item hugs its glyph (its 36 dp touch width comes from the trailing group), and is 36 dp high.
        assertTrue(cameraView.measuredWidth < (36 * density).toInt())
        assertTrue(cameraView.measuredHeight >= (36 * density).toInt())
        assertEquals(View.IMPORTANT_FOR_ACCESSIBILITY_NO, dividerView.importantForAccessibility)
        assertEquals("Camera", cameraView.contentDescription)
        assertEquals("Search", searchView.titleLabel.text.toString())

        // Each item is drawn by CollectionViewClassifyMenu's CYLTagButton: the item's title, icon, badge and animated icon.
        assertTrue(cameraView is CYLTagButton)
        assertEquals("Search", searchView.title)
        assertNull(cameraView.title)
        assertSame(camera.image, cameraView.image)
        camera.badgeValue = "5"
        camera.badgeColor = Color.YELLOW
        assertEquals("5", cameraView.badgeValue)
        assertEquals(Color.YELLOW, cameraView.badgeAttributes?.get("color"))
        assertEquals(Color.YELLOW, cameraView.badgeAnchorView.cylBadgeBackgroundColor)
        camera.badgeValue = null
        camera.badgeColor = null
        val animationURL = Uri.parse("file:///nonexistent/CYLSearchBarItemIcon.json")
        camera.animationURL = animationURL
        assertEquals(animationURL.toString(), cameraView.animationURL)
        camera.animationURL = null
        assertNull(cameraView.animationURL)

        // Events: the delegate first, then the handler; a disabled item ignores taps; a selectable item toggles.
        cameraView.performClick()
        assertEquals(1, cameraTaps)
        assertEquals(listOf(camera), selected)
        camera.isEnabled = false
        cameraView.performClick()
        assertEquals(1, cameraTaps)
        camera.isEnabled = true
        camera.isSelectable = true
        assertNull(bar.selectedItem)
        assertEquals(-1, bar.selectedIndex)
        cameraView.performClick()
        assertTrue(camera.isSelected)
        assertSame(camera, bar.selectedItem)
        assertEquals(0, bar.selectedIndex)

        // Badge, text attributes and tint.
        camera.badgeValue = "3"
        // CYLBadge draws it, and a color that was taken back goes back to CYLBadge's own.
        assertTrue(cameraView.isShowingBadge)
        assertEquals("3", cameraView.badgeValue)
        assertTrue(cameraView.badgeAnchorView.cylBadgeBackgroundColor != Color.YELLOW)
        camera.badgeValue = null
        assertFalse(cameraView.isShowingBadge)
        search.setTitleTextAttributes(CYLSearchBarItemTextAttributes(color = Color.BLUE), CYLSearchBarItemState.Normal)
        assertEquals(Color.BLUE, search.titleTextAttributes(CYLSearchBarItemState.Normal)?.color)
        assertEquals(Color.BLUE, searchView.titleLabel.currentTextColor)
        bar.itemTintColor = Color.GREEN
        assertEquals(Color.GREEN, cameraView.style!!.iconColorForState(CYLControlState.SELECTED))

        // The fixed bordered style, and removal.
        bar.searchBarStyle = CYLSearchBarStyle.Bordered
        assertEquals(1f, bar.fieldBorderWidth)
        assertTrue(bar.fieldBorderColor != null)
        // A visible line, not the faint separator: 60% alpha of the secondary label color (light mode here), about 3:1 on the page.
        assertEquals(153, Color.alpha(bar.fieldBorderColor!!))
        bar.removeItem(divider)
        assertEquals(listOf(camera, search), bar.items)
        assertNull(divider.searchBarView)
        assertNull(dividerView.parent)
        bar.addItem(CYLSearchBarItemStyle.Divider, null, null, 1)
        assertEquals(CYLSearchBarItemStyle.Divider, bar.items[1].style)
        bar.removeAllItems()
        assertTrue(bar.items.isEmpty())

        // Plain values from the cross-platform wrappers (Flutter, React Native).
        val wrapped = CYLSearchBarItem.fromMap(activity, mapOf("style" to "icon", "title" to "Camera", "image" to "camera", "accessibilityIdentifier" to "camera", "isSelectable" to true, "badgeValue" to ""))
        assertEquals(CYLSearchBarItemStyle.Icon, wrapped.style)
        assertTrue(wrapped.image != null)
        assertEquals("camera", wrapped.itemAccessibilityIdentifier)
        assertTrue(wrapped.isSelectable)
        assertEquals("", wrapped.badgeValue)
        assertEquals(CYLSearchBarItemStyle.Divider, CYLSearchBarItem.fromMap(activity, mapOf("style" to "divider")).style)
        assertEquals(CYLSearchBarItemStyle.Text, CYLSearchBarItem.fromMap(activity, mapOf("style" to "text", "title" to "Search")).style)
    }

    @Test
    fun aBadgeStaysInsideAnItemTheFieldCapsInHeight() {
        val item = CYLSearchBarItem.textItem("Messages", null)
        item.badgeValue = "3"
        val view = item.itemView(activity)
        val height = (36 * activity.resources.displayMetrics.density).toInt()
        view.measure(View.MeasureSpec.makeMeasureSpec(0, View.MeasureSpec.UNSPECIFIED), View.MeasureSpec.makeMeasureSpec(height, View.MeasureSpec.EXACTLY))
        view.layout(0, 0, view.measuredWidth, height)
        val badge = view.badgeAnchorView.cylBadge!!
        assertTrue("top ${badge.top}", badge.top >= 0)
        assertTrue("right ${badge.right} of ${view.width}", badge.right <= view.width)
        // A new value makes CYLBadge place the badge again; the next layout pass keeps it inside too.
        item.badgeValue = "99"
        view.measure(View.MeasureSpec.makeMeasureSpec(0, View.MeasureSpec.UNSPECIFIED), View.MeasureSpec.makeMeasureSpec(height, View.MeasureSpec.EXACTLY))
        view.layout(0, 0, view.measuredWidth, height)
        val updated = view.badgeAnchorView.cylBadge!!
        assertTrue("top ${updated.top}", updated.top >= 0)
        assertTrue("right ${updated.right} of ${view.width}", updated.right <= view.width)
    }

    @Test
    fun theSearchButtonKeepsItsLookWhenRebuiltAndGivesItBack() {
        val bar = CYLSearchBarView(activity)
        val ownHeight = bar.searchButtonItem.itemHeight
        bar.setSearchButtonLook(mapOf("itemHeight" to 40, "badgeValue" to "3", "accessibilityIdentifier" to "go"))
        assertEquals(40f, bar.searchButtonItem.itemHeight)
        bar.searchButtonStyle = CYLSearchBarSearchButtonStyle.Text
        assertEquals(40f, bar.searchButtonItem.itemHeight)
        assertEquals("3", bar.searchButtonItem.badgeValue)
        assertEquals("go", bar.searchButtonItem.itemAccessibilityIdentifier)
        bar.setSearchButtonLook(emptyMap())
        bar.searchButtonStyle = CYLSearchBarSearchButtonStyle.Icon
        assertEquals(ownHeight, bar.searchButtonItem.itemHeight)
        assertNull(bar.searchButtonItem.badgeValue)
        assertEquals("CYLSearchBarSearchButton", bar.searchButtonItem.itemAccessibilityIdentifier)
    }

    @Test
    fun submitFromKeyboardRunsTheEditingHandlerOfAnEditingBar() {
        val bar = CYLSearchBarView.editingBar(activity, "Name", "Save")
        var refuse = true
        val submitted = mutableListOf<String>()
        bar.delegate = object : CYLSearchBarViewDelegate {
            override fun searchBarViewShouldSubmitText(searchBarView: CYLSearchBarView, text: String) = !refuse
        }
        bar.editingSubmitHandler = { _, text -> submitted.add(text) }
        bar.text = " Ada "
        bar.submitFromKeyboard()
        assertTrue(submitted.isEmpty())
        refuse = false
        bar.submitFromKeyboard()
        assertEquals(listOf("Ada"), submitted)
    }

    @Test
    fun aChangeOfTheDefaultAppearanceReachesTheStylesMadeAfterwards() {
        val before = CYLSearchBarAppearance.defaultAppearance(activity)
        try {
            CYLSearchBarAppearance.defaultChanges = { it.tintColor = Color.RED }
            val after = CYLSearchBarAppearance.defaultAppearance(activity)
            assertEquals(Color.RED, after.tintColor)
            assertEquals(before.fieldBackgroundColor, after.fieldBackgroundColor)
            assertTrue(before.tintColor != Color.RED)
        } finally {
            CYLSearchBarAppearance.defaultChanges = null
        }
    }

    @Test
    fun anItemMapCarriesTheLookAndKeepsTheDefaultsOfWhatItLeavesOut() {
        val plain = CYLSearchBarItem.fromMap(activity, mapOf("style" to "icon", "image" to "camera"))
        assertNull(plain.tintColor)
        assertNull(plain.contentInsets)
        assertEquals(0f, plain.itemHeight)
        assertEquals(android.util.SizeF(22f, 22f), plain.imageSize)
        val item = CYLSearchBarItem.fromMap(activity, mapOf(
            "style" to "icon", "image" to "camera", "selectedImage" to "mic", "itemAccessibilityLabel" to "Take a photo",
            "tintColor" to 0xFF336699L, "backgroundColor" to "#112233", "selectedBackgroundColor" to "#80112233",
            "borderColor" to "not a color", "badgeColor" to 0xFF00FF00L, "cornerRadius" to 6, "borderWidth" to 1.5,
            "itemHeight" to 40, "badgeSize" to 12, "imageSize" to listOf(24, 18), "contentInsets" to listOf(1, 2, 3, 4),
            "badgeContentInsets" to listOf(1.0, 2.0), "imagePositionAdjustment" to listOf(1, -1),
            "titlePositionAdjustment" to listOf(2, -2), "badgePositionAdjustment" to listOf(3, -3),
        ))
        assertTrue(item.selectedImage != null)
        assertEquals("Take a photo", item.itemAccessibilityLabel)
        assertEquals(0xFF336699.toInt(), item.tintColor)
        assertEquals(0xFF112233.toInt(), item.backgroundColor)
        assertEquals(0x80112233.toInt(), item.selectedBackgroundColor)
        assertNull(item.borderColor)
        assertEquals(0xFF00FF00.toInt(), item.badgeColor)
        assertEquals(6f, item.cornerRadius)
        assertEquals(1.5f, item.borderWidth)
        assertEquals(40f, item.itemHeight)
        assertEquals(12f, item.badgeSize)
        assertEquals(android.util.SizeF(24f, 18f), item.imageSize)
        assertEquals(listOf(1f, 2f, 3f, 4f), item.contentInsets!!.toList())
        assertEquals(listOf(4f, 0f, 4f, 0f), item.badgeContentInsets.toList())
        assertEquals(listOf(1f, -1f), item.imagePositionAdjustment.toList())
        assertEquals(listOf(2f, -2f), item.titlePositionAdjustment.toList())
        assertEquals(listOf(3f, -3f), item.badgePositionAdjustment.toList())
    }
}
