internal import ExpoModulesCore
import Foundation

private class UpdatesReactDelegateBase: ExpoReactDelegateHandler {
  override dynamic func bundleURL(reactDelegate: ExpoReactDelegate) -> URL? { nil }
}

@objc(ExpoModulesProvider)
internal final class ExpoModulesProvider: ExpoBaseModulesProvider {
  override func getModuleClasses() -> [ExpoModuleTupleType] {
    super.getModuleClasses() + [(module: Updates.self, name: nil)]
  }

  override func getReactDelegateHandlers() -> [ExpoReactDelegateHandlerTupleType] {
    super.getReactDelegateHandlers() + [
      (
        packageName: "updates",
        handler: UpdatesCreateReactDelegateHandler(UpdatesReactDelegateBase.self) {
          #if DEBUG
            return nil
          #else
            return Updates.bundleURL()
          #endif
        } as! ExpoReactDelegateHandler.Type
      )
    ]
  }
}
