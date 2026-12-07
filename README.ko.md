# Mac7zip

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [한국어](README.ko.md) | [日本語](README.ja.md)

7-Zip을 위한 네이티브 macOS GUI — **Windows 7-Zip 파일 관리자**를 충실히 재현했으며, **공식 7-Zip 엔진**(`7zz`)으로 구동됩니다. 압축 파일을 더블클릭해 탐색하고, 파일이나 폴더만 따로 압축 해제하고, 새 압축 파일을 만들거나 테스트할 수 있습니다 — 익숙한 7-Zip 레이아웃 그대로.

> **세계에서 가장 쓰기 쉽고 안정적인 Mac 압축 도구 중 하나일 수 있습니다 — 완전 무료이며 오픈 소스입니다.**

> 최신 빌드는 [Releases](https://github.com/git8e/Mac7zip/releases) 페이지에서 다운로드하세요(DMG).

## 왜 만들었나

macOS용 7-Zip은 명령줄 도구(`7zz`)만 제공합니다:

- 압축 파일 내부의 파일 트리를 미리 볼 수 없습니다;
- 특정 파일이나 폴더만 압축 해제할 수 없습니다;
- 생성 / 추가 / 테스트 모두 수동으로 인자를 입력해야 합니다.

Mac7zip은 네이티브 SwiftUI/AppKit 인터페이스를 추가해 Windows 7-Zip 파일 관리자와 같은 경험을 제공합니다: 메뉴 막대, 도구 모음(Add / Extract / Test / Delete / Info), 경로 표시줄, **왼쪽 폴더 트리 + 오른쪽 세부 목록**, 상태 표시줄.

## 기능

- **압축 파일 열기 / 탐색**: 7z, zip, rar, tar, gz, bz2, xz, iso, wim, cab, rpm, deb, jar… (7-Zip 엔진이 지원하는 모든 형식)
- **파일 트리 미리보기**: 왼쪽 폴더 트리, 오른쪽에는 익숙한 열(이름 / 크기 / 압축 크기 / 수정 날짜 / 속성 / CRC / 방식 / 암호화)이 있는 세부 목록; 더블클릭으로 폴더 진입
- **세 가지 보기 모드** — 아이콘, 목록, 세부 정보 — 접을 수 있는 폴더 트리 패널과 **편집 가능한 경로 표시줄**(폴더를 입력하고 Return을 누르면 이동)
- **정렬 가능한 열**(헤더 클릭)과 모든 항목을 한 번에 나열하는 **Flat View**
- **압축 파일 내부의 파일 열기**: 더블클릭하면 압축을 풀고 기본 앱으로 엽니다(중첩 압축 파일은 Mac7zip 내부에서 열림), **Open Outside / View / Edit** 포함
- **오른쪽 클릭 컨텍스트 메뉴**와 전체 **File / Edit / View** 메뉴(모두 선택, 선택 해제, 선택 반전, 열 선택)
- 압축 파일 내부에서 항목 **이름 변경**, **Create Folder / Create File**
- **Copy To… / Move To…**로 선택한 항목을 디스크의 폴더로 복사/이동
- **선택한 항목만 압축 해제**: 파일이나 폴더를 선택하고 재귀적으로 처리하며, 중복된 "상위 + 하위" 선택은 자동으로 합칩니다; 경로 모드(전체 / 경로 없음), 덮어쓰기 모드, *루트 폴더 중복 제거*, 암호 및 암호 표시
- **새 압축 파일 / 압축 파일에 추가**: 형식, 압축 수준, 압축 방식, 사전 크기, CPU 스레드, 솔리드 모드, 업데이트 모드(add & replace / update & add / freshen / synchronize), 경로 모드, 분할 볼륨, 암호 + 파일 이름 암호화, *압축 후 원본 파일 삭제*
- **무결성 테스트**, **압축 파일 내부 항목 삭제**, **Checksum**(CRC32 / CRC64 / SHA1 / SHA256 / BLAKE2sp)
- 드래그 앤 드롭으로 열기, 압축 파일에서 항목을 **밖으로** 드래그해 압축 해제, Finder "Open With", 명령줄에서 압축 파일 열기
- 작업 진행률 및 취소

## 다른 도구와 비교

Mac7zip의 가장 큰 장점은 **가격: 완전 무료이며 오픈 소스**입니다. macOS에서 흔히 쓰는 압축 도구와 비교하면 다음과 같습니다(가격은 각 공식 사이트 기준, 2026년 10월):

| 도구 | 가격 | 오픈 소스 | 네이티브 macOS GUI | 공식 7-Zip 엔진 | 7z 생성 / 업데이트 | 압축 파일 내부 탐색 |
| --- | --- | --- | --- | --- | --- | --- |
| **Mac7zip** | **무료** | ✅ | ✅ | ✅ 공식 `7zz` | ✅ | ✅ |
| 7-Zip 공식(macOS) | 무료 | ✅(LGPL) | ❌ CLI만(`7zz`) | ✅ | ✅(CLI) | ❌ |
| macOS 아카이브 유틸리티 | 무료(시스템) | ❌ | ✅ 압축 해제만 | ❌ | ❌ | ❌ |
| The Unarchiver | 무료 | ❌ | ✅ 압축 해제만 | ❌ | ❌ | ⚠️ 제한적 |
| Keka | 웹사이트 무료 / Mac App Store $6.49 | ❌ | ✅ | ❌ | ✅ | ✅ |
| Bandizip for Mac | $21.99 | ❌ | ✅ | ❌ | ✅ | ✅ |
| BetterZip 6 | $35(1회 구매) | ❌ | ✅ | ❌ | ✅ | ✅ |
| WinZip Mac | 유료(연간 구독) | ❌ | ✅ | ❌ | ❌(Zip/ZipX만) | ✅ |

**Mac7zip이 더 나은 이유**

- **가격 우선**: 완전 무료이며 오픈 소스 — 구매도 구독도 필요 없습니다. 위의 다른 도구는 유료(Keka App Store $6.49, Bandizip $21.99, BetterZip $35, WinZip Mac 연간 구독)이거나 무료지만 압축 해제 전용 / 명령줄 전용입니다.
- **완전한 그래픽 경험**: 네이티브 SwiftUI/AppKit 파일 관리자 창(폴더 트리 + 세부 목록, 세 가지 보기 모드, 편집 가능한 경로 표시줄) — macOS용 공식 7-Zip에는 GUI가 전혀 없습니다.
- **항상 최신 7-Zip**: 공식 `7zz` 엔진을 직접 구동하므로 7z/LZMA2 지원과 형식 범위가 항상 업스트림 7-Zip을 따릅니다.
- **압축 파일 안에서 직접 작업**: 압축을 풀지 않고 탐색하고, 항목 열기 / 이름 변경 / 생성 / 삭제, 항목을 밖으로 드래그해 압축 해제.

> "공식 7-Zip 엔진"은 Igor Pavlov가 배포한 `7zz`/`7z` 바이너리를 직접 호출한다는 뜻입니다. 가격은 각 공식 사이트(2026년 10월)를 기준으로 정리했으며 변경될 수 있습니다. 모든 제품 이름과 상표는 각 소유자에게 있습니다.

## 파일 연결

설치된 Mac7zip을 처음 실행하면 7z, zip, rar, tar, gz, bz2, xz, zst 등 일반적인 압축 형식의 기본 앱으로 자동 등록되어, 압축 파일을 더블클릭하면 자동 압축 해제 대신 Mac7zip에서 바로 탐색합니다. 디스크 이미지(.dmg/.iso)는 계속 시스템이 처리합니다.

언제든지 **Associate ▸ Open Archives with Mac7zip by Default**로 다시 연결하거나, **Associate ▸ Restore System Default Handlers**로 macOS에 연결을 돌려줄 수 있습니다.

## 언어

앱은 기본적으로 시스템 언어(영어 / 중국어 간체)를 따르며, **Language** 메뉴에서 언제든지 수동으로 전환할 수 있습니다 — 변경 사항은 즉시 적용됩니다.

## 설치

Mac7zip은 DMG로 배포됩니다. **요구 사항:** macOS 13 이상 — Apple Silicon과 Intel 모두 지원(범용 `7zz` 엔진 내장).

1. **다운로드**: [Releases](https://github.com/git8e/Mac7zip/releases) 페이지에서 최신 `Mac7zip-<버전>.dmg`를 다운로드합니다.
2. **DMG 열기**(더블클릭). 왼쪽에 Mac7zip 아이콘, 오른쪽에 **Applications** 바로가기가 있는 설치 창이 열리고, 가운데 화살표가 무엇을 해야 하는지 알려줍니다.
3. **설치**: **Mac7zip**을 **Applications** 위로 드래그합니다.
4. **추출**: 설치가 끝나면 DMG를 휴지통으로 드래그해 추출합니다. 더 이상 필요하지 않습니다.
5. **실행**: *Applications*에서 실행합니다. 첫 실행은 시스템에 의해 차단될 수 있습니다. 다음 중 하나로 허용하세요:
   - *Applications*에서 **Control-클릭(오른쪽 클릭) Mac7zip → 열기 → 다시 열기**; 또는
   - **시스템 설정 ▸ 개인정보 보호 및 보안**을 열고 아래로 스크롤한 뒤 Mac7zip 메시지 옆의 **그래도 열기**를 클릭합니다.

처음 한 번 성공적으로 실행한 뒤에는 평소처럼 열 수 있습니다.

> **"Mac7zip이 손상되었기 때문에 열 수 없습니다"?** 이 메시지는 macOS가 다운로드에 격리 플래그를 붙였다는 뜻일 뿐입니다. 아래 명령을 한 번 실행해 플래그를 제거한 뒤 다시 여세요:
>
> ```bash
> xattr -dr com.apple.quarantine /Applications/Mac7zip.app
> ```
>
> 이 저장소의 Releases 페이지에서 다운로드한 빌드에만 실행하세요.

직접 빌드하려면 아래 [소스에서 빌드](#소스에서-빌드)를 참고하세요.

## 소스에서 빌드

macOS 13+와 Xcode 명령줄 도구(Swift 6)가 필요합니다.

```bash
make build   # 컴파일
make run     # 소스에서 실행(Vendor/7zz 사용)
make app     # build/Mac7zip.app 생성
make dmg     # 빌드 + build/Mac7zip-1.2.4.dmg 생성
open build/Mac7zip.app
```

`Vendor/7zz`가 없으면:

```bash
make engine  # 공식 엔진 다운로드(Scripts/fetch_engine.sh)
```

### 엔진 자동 업데이트

내장 엔진은 자동으로 최신 상태를 유지합니다. 예약된 GitHub Actions 워크플로([`update-engine.yml`](.github/workflows/update-engine.yml))가 [업스트림 7-Zip 릴리스](https://github.com/ip7z/7zip/releases)를 확인하고, 더 새로운 macOS `7zz`가 나오면 엔진을 교체하고 Mac7zip 패치 버전을 올린 뒤 DMG를 빌드해 새 Release를 게시합니다.

## 아키텍처

```
Sources/Mac7zip/
  Engine/     공식 7zz 래핑: 프로세스 호출, -slt 파싱, 진행률, 암호 감지
  Models/     데이터 모델과 디렉터리 트리 빌더
  State/      AppModel: 탐색, 선택, 압축 해제/압축/테스트/삭제
  Views/      SwiftUI 셸 + NSOutlineView / NSTableView 브리지
Vendor/7zz     공식 7-Zip 엔진(범용 바이너리)
Resources/     앱 아이콘 + en.lproj / zh-Hans.lproj 언어 파일
Scripts/       빌드, 패키징, 엔진 다운로드 스크립트
Tests/         엔진 및 뷰 모델 테스트(Swift Testing)
```

주요 구현 노트:

- **압축 알고리즘을 다시 구현하지 않음**: 모든 압축 / 압축 해제 / 테스트를 `7zz`에 위임하므로 형식 지원이 항상 공식 엔진을 따릅니다.
- **파일 트리**: `7zz l -slt`(기계 판독 가능) 출력을 파싱해 디렉터리 트리로 만듭니다.
- **진행률**: `-bb1`의 "파일당 한 줄" 출력으로 진행률 표시줄과 현재 파일 이름을 구동합니다.
- **암호화된 압축 파일이 멈추지 않음**: 자식 프로세스의 stdin은 항상 `/dev/null`에 연결됩니다. 출력 텍스트에서 "암호 필요 / 잘못된 암호"를 감지해 암호 시트를 표시하고 다시 시도합니다.

## 테스트

```bash
swift test
```

엔진 위치, 생성 / 목록 / **단일 파일 압축 해제** / 테스트, 암호화 압축 파일 암호 처리, `-slt` 파싱, UI를 구동하는 탐색/선택 로직을 다룹니다.

## 진단 (GUI 없이)

```bash
./build/Mac7zip.app/Contents/MacOS/Mac7zip --check-engine
./build/Mac7zip.app/Contents/MacOS/Mac7zip --list /path/to/archive.7z
./build/Mac7zip.app/Contents/MacOS/Mac7zip --strings          # 현재 언어의 로컬라이즈된 문자열
```

## 라이선스

- 7-Zip 엔진(`Vendor/7zz`): © Igor Pavlov, GNU LGPL 라이선스 — `THIRD_PARTY/7-Zip-License.txt` 참고.
- 앱 아이콘: 7-Zip 공식 아이콘, Wikimedia Commons 벡터 버전 — LGPL — `THIRD_PARTY/7-Zip-Icon-License.txt` 참고.
- Mac7zip 자체: MIT 라이선스 — `LICENSE` 참고.
