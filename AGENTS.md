# `@song-react/expo-updates`

## 适用范围

- 本包用于 Expo 57–58、React Native 0.86–0.88 的 iOS 原生热更新；Expo Go 不支持。
- Debug 使用 Metro；更新下载和切换需在重新构建的 Release App 中验证。
- 原生模块名为 `Updates`。修改原生代码或原生依赖后，必须升级 App 版本并重新构建，不能只发 OTA。

## 接入

- 在 `app.config.ts` 的 `plugins` 中注册 `@song-react/expo-updates`，安装 `expo-file-system` 和 `expo-application`，然后运行 iOS prebuild 并重新构建 App。
- 更新检查固定请求 `http://localhost:3000/api/manifest`。调用检查前，宿主 App 先准备本地代理；代理可按当前业务线路转发到更新服务。
- 导入默认对象 `Updates`。`Updates.useUpdates()` 是订阅更新状态的 React hook；用 `checkForUpdateAsync()` 检查，`fetchUpdateAsync()` 下载，`reloadAsync()` 切换到已下载更新。

## 启动更新流程

宿主 App 可在启动更新组件中处理更新流程：App 回到前台且网络可用时，先准备本地代理，再调用 `Updates.checkForUpdateAsync()`；有更新时调用 `Updates.fetchUpdateAsync()`。下载完成后 `isUpdatePending` 变为 `true`，再调用 `Updates.reloadAsync()`。

```tsx
import { useEffect } from 'react';
import { Text } from 'react-native';
import Updates from '@song-react/expo-updates';

export function UpdateBootstrap() {
  const {
    isChecking,
    checkError,
    availableUpdate,
    isDownloading,
    downloadError,
    downloadProgress,
    isUpdatePending,
    isRestarting,
  } = Updates.useUpdates();

  useEffect(() => {
    if (availableUpdate) Updates.fetchUpdateAsync();
  }, [availableUpdate]);

  useEffect(() => {
    if (!isUpdatePending) return;
    const timer = setTimeout(async () => {
      await Updates.reloadAsync();
    }, 500);
    return () => clearTimeout(timer);
  }, [isUpdatePending]);

  const message = isRestarting
    ? '↻'
    : isUpdatePending
      ? '✓'
      : downloadError
        ? '!'
        : isDownloading
          ? '↓'
          : availableUpdate
            ? '*'
            : checkError
              ? '!'
              : isChecking
                ? '…'
                : undefined;

  return <Text>{message}</Text>;
}
```

`downloadProgress` 范围为 `0` 到 `1`，可乘以 `100` 显示百分比。检查和下载错误分别从 `checkError`、`downloadError` 读取。

## 更新匹配

- 只有 manifest 的 `runtimeVersion`、`extra.expoClient`（或 `extra.expoConfig`）里的 `version` 与当前原生 App 版本一致，`ios.bundleIdentifier` 与当前 Bundle ID 一致，并且 `createdAt` 晚于当前运行包时，才会报告有更新。
- 检查阶段校验 manifest 和资产 metadata；下载阶段逐文件校验 SHA-256。SHA-256 校验文件与 manifest 是否一致，不负责认证 manifest 来源。
- `downloadedUpdate` 和 `isUpdatePending` 表示更新已下载并准备切换；`currentlyRunning`、`updateId` 和 `createdAt` 表示当前运行包。
