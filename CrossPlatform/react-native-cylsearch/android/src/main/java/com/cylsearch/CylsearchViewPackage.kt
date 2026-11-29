package com.cylsearch

import com.facebook.react.BaseReactPackage
import com.facebook.react.bridge.NativeModule
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.module.model.ReactModuleInfo
import com.facebook.react.module.model.ReactModuleInfoProvider
import com.facebook.react.uimanager.ViewManager

class CylsearchViewPackage : BaseReactPackage() {
  override fun createViewManagers(reactContext: ReactApplicationContext): List<ViewManager<*, *>> {
    return listOf(CylsearchViewManager(), CylsearchBarViewManager(), CylsearchListViewManager(), CylsearchTagListViewManager(), CylsearchPlaceholderViewManager())
  }

  override fun getModule(name: String, reactContext: ReactApplicationContext): NativeModule? =
    if (name == NativeCylsearchResourcesSpec.NAME) CylsearchResourcesModule(reactContext) else null

  override fun getReactModuleInfoProvider() = ReactModuleInfoProvider {
    val name = NativeCylsearchResourcesSpec.NAME
    mapOf(
      name to ReactModuleInfo(
        name, CylsearchResourcesModule::class.java.name,
        canOverrideExistingModule = false, needsEagerInit = false, isCxxModule = false, isTurboModule = true))
  }
}
