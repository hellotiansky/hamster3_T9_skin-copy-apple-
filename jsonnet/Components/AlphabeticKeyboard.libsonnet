local fonts = import '../Constants/Fonts.libsonnet';
local colors = import '../Constants/Colors.libsonnet';
local params = import '../Constants/Keyboard.libsonnet';
local basicStyle = import 'BasicStyle.libsonnet';
local preedit = import 'Preedit.libsonnet';
local toolbar = import 'Toolbar.libsonnet';
local t9Keyboard = import 'T9Keyboard.libsonnet';
local utils = import 'Utils.libsonnet';

// MARK: - 26 键顶部功能工具栏（移植自 T9_skin_short_press_copy_ios）
// 26 键通过 t9Keyboard.topArea(isDark, isPortrait) 复用与 T9/数字键盘对齐高度的顶部区域
// （预编辑区 + 拼音音节行 + 分隔线 + 间隔 + 候选词行），但 26 键没有 RIME 候选，
// topArea 内部的 horizontalCandidatesLayout 永远不会被触发显示（只有真的出现候选字
// 时才会盖上来）；topArea 返回的 toolbarLayout 来自 Toolbar.libsonnet 的 newToolbar，
// 默认是空的 {}，这才是空闲态实际显示的内容。
// 这里复用候选词行（t9HorizontalCandidatesRowStyle）放 10 个功能图标按钮，
// 上面三行继续留空（复用 t9PinyinDividerSpacer，不显示分隔线），
// 总高度与原来完全一致，不影响三种键盘的切换高度。
// 图标用 iPhone 系统自带的 SF Symbols，颜色走 toolbarButtonForegroundColor
// （浅色黑/深色白），与键盘里其它系统功能键配色一致；按下时弹出气泡显示文字说明。
// 原来挂在字母键下滑手势上的这 10 个功能已从 Constants/Keyboard.libsonnet 中移除，
// 全部改由这个工具栏触发。
// 从左到右：行首、TAB、全选、剪切、复制、粘贴、清空、撤销、换行、行尾
local functionToolbarIcons = [
  { name: 'funcLineStartButton', systemImageName: 'arrow.left.to.line', action: { shortcut: '#行首' }, hintText: '行首' },
  { name: 'funcTabButton', systemImageName: 'increase.indent', action: 'tab', hintText: 'Tab' },
  { name: 'funcSelectAllButton', systemImageName: 'doc.viewfinder.fill', action: { shortcut: '#selectText' }, hintText: '全选' },
  { name: 'funcCutButton', systemImageName: 'scissors', action: { shortcut: '#cut' }, hintText: '剪切' },
  { name: 'funcCopyButton', systemImageName: 'doc.on.doc.fill', action: { shortcut: '#copy' }, hintText: '复制' },
  { name: 'funcPasteButton', systemImageName: 'arrow.down.doc.fill', action: { shortcut: '#paste' }, hintText: '粘贴' },
  { name: 'funcClearButton', systemImageName: 'trash.fill', action: { shortcut: '#deleteText' }, hintText: '清空' },
  { name: 'funcUndoButton', systemImageName: 'arrow.uturn.left.square.fill', action: { shortcut: '#undo' }, hintText: '撤销' },
  { name: 'funcNewlineButton', systemImageName: 'return.left', action: { shortcut: '#换行' }, hintText: '换行' },
  { name: 'funcLineEndButton', systemImageName: 'arrow.right.to.line', action: { shortcut: '#行尾' }, hintText: '行尾' },
];

// MARK: - 顶部音节占位行左右两端「元书设置」「收起键盘」按钮
// 原本完全空白的音节占位行（t9PinyinRowStyle）左右两端放这两个按钮，中间透明占位格
// 自动填满剩余空间；与 T9 拼音键盘工具栏左右按钮完全同款（同样的图标、动作、宽度比例
// 0.2、近乎透明的工具栏底色背景），下方候选词行仍是原来的 10 个编辑功能图标，不受影响。
// 「元书设置」「收起键盘」不设点按气泡。
local funcSettingsButtonName = 'funcSettingsButton';
local newFuncSettingsButton(isDark) = {
  [funcSettingsButtonName]: {
    size: { width: { percentage: 0.2 } },
    backgroundStyle: basicStyle.keyboardBackgroundStyleName,
    foregroundStyle: funcSettingsButtonName + 'ForegroundStyle',
    action: { shortcut: '#keyboardMenu' },
  },
  [funcSettingsButtonName + 'ForegroundStyle']: utils.newSystemImageStyle({
    systemImageName: 'slider.horizontal.3',
    normalColor: colors.toolbarButtonForegroundColor,
    highlightColor: colors.toolbarButtonHighlightedForegroundColor,
    fontSize: fonts.toolbarButtonImageFontSize,
  }, isDark),
};

local funcDismissButtonName = 'funcDismissButton';
local newFuncDismissButton(isDark) = {
  [funcDismissButtonName]: {
    size: { width: { percentage: 0.2 } },
    backgroundStyle: basicStyle.keyboardBackgroundStyleName,
    foregroundStyle: funcDismissButtonName + 'ForegroundStyle',
    action: 'dismissKeyboard',
  },
  [funcDismissButtonName + 'ForegroundStyle']: utils.newSystemImageStyle({
    systemImageName: 'keyboard.chevron.compact.down',
    normalColor: colors.toolbarButtonForegroundColor,
    highlightColor: colors.toolbarButtonHighlightedForegroundColor,
    fontSize: fonts.toolbarButtonImageFontSize,
  }, isDark),
};

// 功能图标按钮的背景直接复用字母键同一套背景样式（basicStyle.alphabeticButtonBackgroundStyleName），
// 颜色、圆角、按下反馈都与常规按键完全一致（浅色白底 / 深色灰底），
// 每个图标自成一个独立的键帽色块，彼此之间有留白区分，整体看起来统一协调。
// 这个样式已经在 new() 里生成过，这里只是引用名字，不用再定义一次。

// 按下气泡（hintStyle）：手指按下图标按钮时弹出一个小气泡显示文字说明，
// 松手或长按面板弹出时自动消失；气泡背景复用字母键长按气泡同一套背景样式
// （alphabeticHintBackgroundStyle），文字颜色复用标准气泡文字色。
local functionToolbarHintSize = { width: 56, height: 40 };
local newFunctionToolbarHints(isDark=false) =
  std.foldl(
    function(acc, icon)
      acc + {
        [icon.name + 'HintStyle']: {
          size: functionToolbarHintSize,
          backgroundStyle: basicStyle.alphabeticHintBackgroundStyleName,
          foregroundStyle: icon.name + 'HintForegroundStyle',
        },
        [icon.name + 'HintForegroundStyle']: utils.newTextStyle({
          text: icon.hintText,
          fontSize: fonts.toolbarButtonTextFontSize,
          fontWeight: 'medium',
          normalColor: colors.standardCalloutForegroundColor,
        }, isDark),
      },
    functionToolbarIcons,
    {}
  );

local newFunctionToolbarButtons(isDark=false) =
  std.foldl(
    function(acc, icon)
      acc + {
        [icon.name]: {
          backgroundStyle: basicStyle.alphabeticButtonBackgroundStyleName,
          foregroundStyle: icon.name + 'ForegroundStyle',
          hintStyle: icon.name + 'HintStyle',
          action: icon.action,
        },
        [icon.name + 'ForegroundStyle']: utils.newSystemImageStyle({
          systemImageName: icon.systemImageName,
          normalColor: colors.toolbarButtonForegroundColor,
          highlightColor: colors.toolbarButtonHighlightedForegroundColor,
          fontSize: fonts.toolbarButtonImageFontSize,
        }, isDark),
      },
    functionToolbarIcons,
    {}
  ) + newFunctionToolbarHints(isDark);

// 布局里复用的行样式名是字符串字面量，和 T9Keyboard.libsonnet 的
// t9TopArea 内部生成的同名样式（t9PinyinRowStyle 等）保持一致，
// 这样就能对上 topArea 已经算好的行高，不需要重新定义高度。
local functionToolbarLayout = [
  {
    VStack: {
      subviews: [
        {
          HStack: {
            style: 't9PinyinRowStyle',
            subviews: [{ Cell: funcSettingsButtonName }, { Cell: 't9PinyinDividerSpacer' }, { Cell: funcDismissButtonName }],
          },
        },
        { HStack: { style: 't9PinyinDividerRowStyle', subviews: [{ Cell: 't9PinyinDividerSpacer' }] } },
        { HStack: { style: 't9PinyinDividerSpacerRowStyle', subviews: [{ Cell: 't9PinyinDividerSpacer' }] } },
        {
          HStack: {
            style: 't9HorizontalCandidatesRowStyle',
            subviews: [{ Cell: icon.name } for icon in functionToolbarIcons],
          },
        },
      ],
    },
  },
];


// 26 键英文输入直接上屏，不经过 preedit；监听实际发出的字母（含大写）和句号动作。
local alphabeticKeyboardActionSymbols = {
  a: 'a', b: 'b', c: 'c', d: 'd', e: 'e', f: 'f', g: 'g',
  h: 'h', i: 'i', j: 'j', k: 'k', l: 'l', m: 'm', n: 'n',
  o: 'o', p: 'p', q: 'q', r: 'r', s: 's', t: 't', u: 'u',
  v: 'v', w: 'w', x: 'x', y: 'y', z: 'z',
  A: 'A', B: 'B', C: 'C', D: 'D', E: 'E', F: 'F', G: 'G',
  H: 'H', I: 'I', J: 'J', K: 'K', L: 'L', M: 'M', N: 'N',
  O: 'O', P: 'P', Q: 'Q', R: 'R', S: 'S', T: 'T', U: 'U',
  V: 'V', W: 'W', X: 'X', Y: 'Y', Z: 'Z',
  period: '.',
};

local alphabeticKeyboardActionNotificationNames = [
  'alphabeticKeyboardAction' + name
  for name in std.objectFields(alphabeticKeyboardActionSymbols)
];

// 蓝色态回车文字写法：
//  'variable'  ：直接使用一个白字样式，text 为 $returnKeyType（keyboardAction 通知里可正常取到
//                回车类型）。不再为每个字母通知重复写 12 条条件样式，浅色 26 键文件约减半，
//                与 T9 之间互相切换更灵敏。
//  'conditions'：原写法，每个通知都带 12 条 $returnKeyType 条件样式。
// 注：T9 的 preeditChanged 通知里取不到回车类型，T9 仍使用条件样式，不受此开关影响。
// 注：不要用 // JavaScript getText() 写在通知的 foregroundStyle 里，实测不生效（文字消失）。
local enterBlueForegroundMode = 'variable';
local alphabeticEnterBlueTextStyleName = 'alphabeticEnterBlueTextStyle';

local alphabeticEnterBlueForegroundStyle =
  if enterBlueForegroundMode == 'variable'
  then alphabeticEnterBlueTextStyleName
  else basicStyle.t9ConfirmBlueForegroundStyleConditions;

local alphabeticKeyboardActionNotifications = {
  ['alphabeticKeyboardAction' + name]: {
    notificationType: 'keyboardAction',
    notificationKeyboardAction: { symbol: alphabeticKeyboardActionSymbols[name] },
    lockedNotificationMatchState: true,
    backgroundStyle: basicStyle.blueButtonBackgroundStyleName,
    foregroundStyle: alphabeticEnterBlueForegroundStyle,
  }
  for name in std.objectFields(alphabeticKeyboardActionSymbols)
};

local newAlphabeticEnterBlueTextStyles(isDark=false) =
  if enterBlueForegroundMode == 'variable' then
    {
      [alphabeticEnterBlueTextStyleName]: basicStyle.newT9ConfirmBlueTextStyles(isDark)[basicStyle.t9ConfirmBlueTextStylePrefix + '0'] {
        text: '$returnKeyType',
      },
    }
  else
    basicStyle.newT9ConfirmBlueTextStyles(isDark);

local hintStyle = {
  hintStyle: {
    size: { width: 50, height: 50 },
  },
};

local topBadgeLabelUpParams = {
  center: {
    y: 0.2,
  },
  fontSize: fonts.iPhone.button.doubleLabelSmallFontSize,
};

local leftBadgeLabelUpParams = {
  center: {
    x: 0.25,
    y: 0.2,
  },
  fontSize: fonts.iPhone.button.doubleLabelSmallFontSize,
};

local rightBadgeLabelUpParams = {
  center: {
    x: 0.75,
    y: 0.2,
  },
  fontSize: fonts.iPhone.button.doubleLabelSmallFontSize,
};

local createSwipeUpHintStyle(isDark, params={}) = {
  [params.name + 'SwipeUpHintForegroundStyle']:
    basicStyle.newAlphabeticButtonHintStyle(isDark) + basicStyle.getKeyboardActionText(params.params),
};

local createSwipeDownHintStyle(isDark, params={}) = {
  [params.name + 'SwipeDownHintForegroundStyle']:
    basicStyle.newAlphabeticButtonHintStyle(isDark) + basicStyle.getKeyboardActionText(params.params),
};

local createButtonForegroundStyle(isDark, params={}) = {
  [params.name + 'ForegroundStyle']:
    basicStyle.newAlphabeticButtonForegroundStyle(isDark, params.params),
};

local createTopBadgeForegroundStyle(isDark, params={}) = {
  [params.name + 'BadgeForegroundStyle']:
    basicStyle.newAlphabeticButtonSwipeForegroundStyle(isDark, params.params + topBadgeLabelUpParams),
};

local createLeftTopBadgeForegroundStyle(isDark, params={}) = {
  [params.name + 'BadgeForegroundStyle']:
    basicStyle.newAlphabeticButtonSwipeForegroundStyle(isDark, params.params + leftBadgeLabelUpParams),
};

local createRightTopBadgeForegroundStyle(isDark, params={}) = {
  [params.name + 'BadgeForegroundStyle']:
    basicStyle.newAlphabeticButtonSwipeForegroundStyle(isDark, params.params + rightBadgeLabelUpParams),
};

// ---- 上滑角标 / 下滑提示 ----
// 角标文字直接取自按键定义里的 swipeUpAction / swipeDownAction；
// 快捷指令（剪切、复制…）没有可显示的字符，用 swipeUpText / swipeDownText 指定文字，
// 也可用 swipeDownSystemImageName 显示 SF Symbols 图标。
local bottomBadgeLabelDownParams = {
  center: {
    y: 0.8,
  },
  fontSize: fonts.iPhone.button.doubleLabelSmallFontSize,
};

// 动作对应的可输入字符；快捷指令、tab 等返回空串
local swipeActionText(action) =
  if std.type(action) == 'object' && std.objectHas(action, 'symbol') then action.symbol
  else if std.type(action) == 'object' && std.objectHas(action, 'character') then action.character
  else '';

local swipeLabelText(p, actionKey, textKey) =
  if std.objectHas(p, textKey) then p[textKey]
  else if std.objectHas(p, actionKey) then swipeActionText(p[actionKey])
  else '';

local newSwipeLetterButton(isDark, button, extraParams={}) =
  local p = button.params;
  local name = button.name;
  local upText = swipeLabelText(p, 'swipeUpAction', 'swipeUpText');
  local downText = swipeLabelText(p, 'swipeDownAction', 'swipeDownText');
  local downImage = if std.objectHas(p, 'swipeDownSystemImageName') then p.swipeDownSystemImageName else '';
  // 上 / 下滑气泡只给能输入字符的动作，快捷指令不弹气泡
  local upHint = if std.objectHas(p, 'swipeUpAction') then swipeActionText(p.swipeUpAction) else '';
  local downHint = if std.objectHas(p, 'swipeDownAction') then swipeActionText(p.swipeDownAction) else '';
  local upBadgeName = name + 'SwipeUpBadgeForegroundStyle';
  local downBadgeName = name + 'SwipeDownBadgeForegroundStyle';
  local upHintName = name + 'SwipeUpHintForegroundStyle';
  local downHintName = name + 'SwipeDownHintForegroundStyle';
  basicStyle.newAlphabeticButton(
    name,
    isDark,
    extraParams
    + p {
      hintStyle: hintStyle.hintStyle
                 + (if upHint != '' then { swipeUpForegroundStyle: upHintName } else {})
                 + (if downHint != '' then { swipeDownForegroundStyle: downHintName } else {}),
    }
    + {
      foregroundStyleName:
        [name + 'ForegroundStyle']
        + (if upText != '' then [upBadgeName] else [])
        + (if downText != '' || downImage != '' then [downBadgeName] else []),
    }
    + {
      foregroundStyle:
        createButtonForegroundStyle(isDark, button)
        + (
          if upText != '' then
            { [upBadgeName]: basicStyle.newAlphabeticButtonSwipeForegroundStyle(isDark, { text: upText } + topBadgeLabelUpParams) }
          else {}
        )
        + (
          if downImage != '' then
            { [downBadgeName]: basicStyle.newAlphabeticButtonSwipeForegroundStyle(isDark, { systemImageName: downImage } + bottomBadgeLabelDownParams) }
          else if downText != '' then
            { [downBadgeName]: basicStyle.newAlphabeticButtonSwipeForegroundStyle(isDark, { text: downText } + bottomBadgeLabelDownParams) }
          else {}
        ),
    }
  )
  + (if upHint != '' then { [upHintName]: basicStyle.newAlphabeticButtonHintStyle(isDark) + { text: upHint } } else {})
  + (if downHint != '' then { [downHintName]: basicStyle.newAlphabeticButtonHintStyle(isDark) + { text: downHint } } else {});


// 标准26键布局
local alphabeticKeyboardLayout(addSemicolon=false) = {
  keyboardLayout: [
    {
      HStack: {
        subviews: [
          {
            Cell: params.keyboard.qButton.name,
          },
          {
            Cell: params.keyboard.wButton.name,
          },
          {
            Cell: params.keyboard.eButton.name,
          },
          {
            Cell: params.keyboard.rButton.name,
          },
          {
            Cell: params.keyboard.tButton.name,
          },
          {
            Cell: params.keyboard.yButton.name,
          },
          {
            Cell: params.keyboard.uButton.name,
          },
          {
            Cell: params.keyboard.iButton.name,
          },
          {
            Cell: params.keyboard.oButton.name,
          },
          {
            Cell: params.keyboard.pButton.name,
          },
        ],
      },
    },
    {
      HStack: {
        subviews: [
          {
            Cell: params.keyboard.aButton.name,
          },
          {
            Cell: params.keyboard.sButton.name,
          },
          {
            Cell: params.keyboard.dButton.name,
          },
          {
            Cell: params.keyboard.fButton.name,
          },
          {
            Cell: params.keyboard.gButton.name,
          },
          {
            Cell: params.keyboard.hButton.name,
          },
          {
            Cell: params.keyboard.jButton.name,
          },
          {
            Cell: params.keyboard.kButton.name,
          },
          {
            Cell: params.keyboard.lButton.name,
          },
          (
            if addSemicolon == true then
              {
                Cell: params.keyboard.semicolonButton.name,
              }
            else {}
          ),
        ],
      },
    },
    {
      HStack: {
        subviews: [
          {
            Cell: params.keyboard.shiftButton.name,
          },
          {
            Cell: params.keyboard.zButton.name,
          },
          {
            Cell: params.keyboard.xButton.name,
          },
          {
            Cell: params.keyboard.cButton.name,
          },
          {
            Cell: params.keyboard.vButton.name,
          },
          {
            Cell: params.keyboard.bButton.name,
          },
          {
            Cell: params.keyboard.nButton.name,
          },
          {
            Cell: params.keyboard.mButton.name,
          },
          {
            Cell: params.keyboard.backspaceButton.name,
          },
        ],
      },
    },
    {
      HStack: {
        subviews: [
          {
            Cell: params.keyboard.abcPinyinButton.name,
          },
          {
            Cell: params.keyboard.symbolicButton.name,
          },
          {
            Cell: params.keyboard.spaceButton.name,
          },
          {
            Cell: params.keyboard.commaButton.name,
          },
          {
            Cell: params.keyboard.enterButton.name,
          },
        ],
      },
    },
  ],
};


local newKeyLayout(isDark=false, isPortrait=true, addSemicolon=true) =
  local keyboardHeight = if isPortrait then params.keyboard.height.iPhone.portrait else params.keyboard.height.iPhone.landscape;
  {
    keyboardHeight: keyboardHeight,
    keyboardStyle: utils.newBackgroundStyle(style=basicStyle.keyboardBackgroundStyleName),
  }
  + alphabeticKeyboardLayout(addSemicolon)

  // First Row
  + newSwipeLetterButton(isDark, params.keyboard.qButton)

  + basicStyle.newAlphabeticButton(
    params.keyboard.wButton.name,
    isDark,
    params.keyboard.wButton.params {
      hintStyle: hintStyle.hintStyle {
        swipeUpForegroundStyle: params.keyboard.twoButton.name + 'SwipeUpHintForegroundStyle',
      },
    }
    + {
      foregroundStyleName: [
        params.keyboard.wButton.name + 'ForegroundStyle',
        params.keyboard.twoButton.name + 'BadgeForegroundStyle',
      ],
    }
    + {
      foregroundStyle:
        createButtonForegroundStyle(isDark, params.keyboard.wButton)
        + createTopBadgeForegroundStyle(isDark, params.keyboard.twoButton),
    }
  ) + createSwipeUpHintStyle(isDark, params.keyboard.twoButton)

  + basicStyle.newAlphabeticButton(
    params.keyboard.eButton.name,
    isDark,
    params.keyboard.eButton.params {
      hintStyle: hintStyle.hintStyle {
        swipeUpForegroundStyle: params.keyboard.threeButton.name + 'SwipeUpHintForegroundStyle',
      },
    }
    + {
      foregroundStyleName: [
        params.keyboard.eButton.name + 'ForegroundStyle',
        params.keyboard.threeButton.name + 'BadgeForegroundStyle',
      ],
    }
    + {
      foregroundStyle:
        createButtonForegroundStyle(isDark, params.keyboard.eButton)
        + createTopBadgeForegroundStyle(isDark, params.keyboard.threeButton),
    }
  ) + createSwipeUpHintStyle(isDark, params.keyboard.threeButton)

  + basicStyle.newAlphabeticButton(
    params.keyboard.rButton.name,
    isDark,
    params.keyboard.rButton.params {
      hintStyle: hintStyle.hintStyle {
        swipeUpForegroundStyle: params.keyboard.fourButton.name + 'SwipeUpHintForegroundStyle',
      },
    }
    + {
      foregroundStyleName: [
        params.keyboard.rButton.name + 'ForegroundStyle',
        params.keyboard.fourButton.name + 'BadgeForegroundStyle',
      ],
    }
    + {
      foregroundStyle:
        createButtonForegroundStyle(isDark, params.keyboard.rButton)
        + createTopBadgeForegroundStyle(isDark, params.keyboard.fourButton),
    }
  ) + createSwipeUpHintStyle(isDark, params.keyboard.fourButton)

  + basicStyle.newAlphabeticButton(
    params.keyboard.tButton.name,
    isDark,
    params.keyboard.tButton.params {
      hintStyle: hintStyle.hintStyle {
        swipeUpForegroundStyle: params.keyboard.fiveButton.name + 'SwipeUpHintForegroundStyle',
      },
    }
    + {
      foregroundStyleName: [
        params.keyboard.tButton.name + 'ForegroundStyle',
        params.keyboard.fiveButton.name + 'BadgeForegroundStyle',
      ],
    }
    + {
      foregroundStyle:
        createButtonForegroundStyle(isDark, params.keyboard.tButton)
        + createTopBadgeForegroundStyle(isDark, params.keyboard.fiveButton),
    }
  ) + createSwipeUpHintStyle(isDark, params.keyboard.fiveButton)

  + basicStyle.newAlphabeticButton(
    params.keyboard.yButton.name,
    isDark,
    params.keyboard.yButton.params {
      hintStyle: hintStyle.hintStyle {
        swipeUpForegroundStyle: params.keyboard.sixButton.name + 'SwipeUpHintForegroundStyle',
      },
    }
    + {
      foregroundStyleName: [
        params.keyboard.yButton.name + 'ForegroundStyle',
        params.keyboard.sixButton.name + 'BadgeForegroundStyle',
      ],
    }
    + {
      foregroundStyle:
        createButtonForegroundStyle(isDark, params.keyboard.yButton)
        + createTopBadgeForegroundStyle(isDark, params.keyboard.sixButton),
    }
  ) + createSwipeUpHintStyle(isDark, params.keyboard.sixButton)

  + basicStyle.newAlphabeticButton(
    params.keyboard.uButton.name,
    isDark,
    params.keyboard.uButton.params {
      hintStyle: hintStyle.hintStyle {
        swipeUpForegroundStyle: params.keyboard.sevenButton.name + 'SwipeUpHintForegroundStyle',
      },
    }
    + {
      foregroundStyleName: [
        params.keyboard.uButton.name + 'ForegroundStyle',
        params.keyboard.sevenButton.name + 'BadgeForegroundStyle',
      ],
    }
    + {
      foregroundStyle:
        createButtonForegroundStyle(isDark, params.keyboard.uButton)
        + createTopBadgeForegroundStyle(isDark, params.keyboard.sevenButton),
    }
  ) + createSwipeUpHintStyle(isDark, params.keyboard.sevenButton)

  + basicStyle.newAlphabeticButton(
    params.keyboard.iButton.name,
    isDark,
    params.keyboard.iButton.params {
      hintStyle: hintStyle.hintStyle {
        swipeUpForegroundStyle: params.keyboard.eightButton.name + 'SwipeUpHintForegroundStyle',
      },
    }
    + {
      foregroundStyleName: [
        params.keyboard.iButton.name + 'ForegroundStyle',
        params.keyboard.eightButton.name + 'BadgeForegroundStyle',
      ],
    }
    + {
      foregroundStyle:
        createButtonForegroundStyle(isDark, params.keyboard.iButton)
        + createTopBadgeForegroundStyle(isDark, params.keyboard.eightButton),
    }
  ) + createSwipeUpHintStyle(isDark, params.keyboard.eightButton)

  + newSwipeLetterButton(isDark, params.keyboard.oButton)

  + newSwipeLetterButton(isDark, params.keyboard.pButton)

  // Second Row
  + newSwipeLetterButton(
    isDark,
    params.keyboard.aButton,
    (
      if addSemicolon == false then
        {
          size:
            { width: '168.75/1125' },
          bounds:
            { width: '111/168.75', alignment: 'right' },
        }
      else {}
    )
  )

  + newSwipeLetterButton(isDark, params.keyboard.sButton)

  + newSwipeLetterButton(isDark, params.keyboard.dButton)

  + newSwipeLetterButton(isDark, params.keyboard.fButton)

  + newSwipeLetterButton(isDark, params.keyboard.gButton)

  + newSwipeLetterButton(isDark, params.keyboard.hButton)

  + newSwipeLetterButton(isDark, params.keyboard.jButton)

  + newSwipeLetterButton(isDark, params.keyboard.kButton)

  + newSwipeLetterButton(
    isDark,
    params.keyboard.lButton,
    (
      if addSemicolon == false then
        {
          size:
            { width: '168.75/1125' },
          bounds:
            { width: '111/168.75', alignment: 'left' },
        }
      else {}
    )
  )

  + (
    if addSemicolon == true then
      basicStyle.newAlphabeticButton(
        params.keyboard.semicolonButton.name,
        isDark,
        params.keyboard.semicolonButton.params {
          hintStyle: hintStyle.hintStyle {
            swipeUpForegroundStyle: params.keyboard.colonButton.name + 'SwipeUpHintForegroundStyle',
          },
        }
        + {
          foregroundStyleName: [
            params.keyboard.semicolonButton.name + 'ForegroundStyle',
            params.keyboard.colonButton.name + 'BadgeForegroundStyle',
          ],
        }
        + {
          foregroundStyle:
            createButtonForegroundStyle(isDark, params.keyboard.semicolonButton)
            + createTopBadgeForegroundStyle(isDark, params.keyboard.colonButton),
        }
      ) + createSwipeUpHintStyle(isDark, params.keyboard.colonButton)
    else {}
  )


  // Third Row

  + basicStyle.newSystemButton(
    params.keyboard.shiftButton.name,
    isDark,
    {
      size:
        { width: { percentage: 0.15 } },
      bounds:
        { width: '151/168.75', alignment: 'left' },
    }
    + params.keyboard.shiftButton.params
    + {
      uppercasedStateForegroundStyle: params.keyboard.shiftButton.name + 'UppercasedForegroundStyle',
    }
    + {
      capsLockedStateForegroundStyle: params.keyboard.shiftButton.name + 'CapsLockedForegroundStyle',
    }
  )
  + {
    [params.keyboard.shiftButton.name + 'UppercasedForegroundStyle']:
      basicStyle.newImageSystemButtonForegroundStyle(isDark, params.keyboard.shiftButton.uppercasedParams),
    [params.keyboard.shiftButton.name + 'CapsLockedForegroundStyle']:
      basicStyle.newImageSystemButtonForegroundStyle(isDark, params.keyboard.shiftButton.capsLockedParams),
  }

  + newSwipeLetterButton(isDark, params.keyboard.zButton)

  + newSwipeLetterButton(isDark, params.keyboard.xButton)


  + newSwipeLetterButton(isDark, params.keyboard.cButton)

  + newSwipeLetterButton(isDark, params.keyboard.vButton)

  + newSwipeLetterButton(isDark, params.keyboard.bButton)

  + newSwipeLetterButton(isDark, params.keyboard.nButton)

  + newSwipeLetterButton(isDark, params.keyboard.mButton)

  // 26 键删除键：上滑清空、下滑撤销（与九键删除键功能一致），
  // 键面只保留删除图标，不显示「清空」「撤销」角标（滑动时弹气泡提示）；数字键盘的删除键不受影响。
  + basicStyle.newSystemButton(
    params.keyboard.backspaceButton.name,
    isDark,
    {
      size:
        { width: { percentage: 0.15 } },
      bounds:
        { width: '151/168.75', alignment: 'right' },
    } + params.keyboard.backspaceButton.params + {
      swipeUpAction: { shortcut: '#deleteText' },
      swipeDownAction: { shortcut: '#undo' },
    },
  )
  // 删除键气泡：上滑弹「清空」、下滑弹「撤销」，点按不弹气泡。
  // 气泡底色不放在 hintStyle.backgroundStyle（点按时也会画出来，成为空白气泡），
  // 而是作为滑动前景数组的第一层（alphabeticHintBackgroundStyle + 文字），只在滑动时出现；
  // hintStyle 本身不设 backgroundStyle / foregroundStyle，点按时什么都不画。
  + {
    [params.keyboard.backspaceButton.name]+: {
      hintStyle: params.keyboard.backspaceButton.name + 'HintStyle',
    },
    [params.keyboard.backspaceButton.name + 'HintStyle']: {
      size: { width: 60, height: 50 },
      swipeUpForegroundStyle: [
        basicStyle.alphabeticHintBackgroundStyleName,
        params.keyboard.backspaceButton.name + 'SwipeUpHintForegroundStyle',
      ],
      swipeDownForegroundStyle: [
        basicStyle.alphabeticHintBackgroundStyleName,
        params.keyboard.backspaceButton.name + 'SwipeDownHintForegroundStyle',
      ],
    },
    [params.keyboard.backspaceButton.name + 'SwipeUpHintForegroundStyle']:
      basicStyle.newAlphabeticButtonHintStyle(isDark, { fontSize: 20 }) + { text: '清空' },
    [params.keyboard.backspaceButton.name + 'SwipeDownHintForegroundStyle']:
      basicStyle.newAlphabeticButtonHintStyle(isDark, { fontSize: 20 }) + { text: '撤销' },
  }

  // Fourth Row

  + basicStyle.newSystemButton(
    params.keyboard.abcPinyinButton.name,
    isDark,
    {
      size:
        { width: { percentage: 0.2 } },
    }
    + params.keyboard.abcPinyinButton.params
  )


  // 英文句点键：不设上滑 / 下滑
  + newSwipeLetterButton(
    isDark,
    params.keyboard.commaButton,
    {
      size:
        { width: { percentage: 0.1 } },
    }
  )

  + basicStyle.newAlphabeticButton(
    params.keyboard.spaceButton.name,
    isDark,
    params.keyboard.spaceButton.params,
    needHint=false
  )

  +
  basicStyle.newSystemButton(
    params.keyboard.symbolicButton.name,
    isDark,
    {
      size:
        { width: { percentage: 0.1 } },
    }
    + params.keyboard.symbolicButton.params,
  )

  + basicStyle.newSystemButton(
    params.keyboard.enterButton.name,
    isDark,
    {
      size:
        { width: { percentage: 0.2 } },
    } + params.keyboard.enterButton.params {
      notification:
        ['returnKeyTypeChangedNotification']
        + (if isDark then [] else alphabeticKeyboardActionNotificationNames),
    }
  )
;

{
  new(isDark, isPortrait, addSemicolon=false):
    local insets = if isPortrait then params.keyboard.button.backgroundInsets.iPhone.portrait else params.keyboard.button.backgroundInsets.iPhone.landscape;

    local extraParams = {
      insets: insets,
    };

    // 与 T9 拼音键盘共用顶部区域（预编辑 + 音节栏 + 候选词栏），三种键盘总高度一致：
    // 来回切换时键盘高度不变（不卡顿、无落差），T9 打字中切过来时候选词也不会叠到按键上。
    t9Keyboard.topArea(isDark, isPortrait)
    // 26 键顶部空闲工具栏：候选词行放 10 个功能图标按钮，音节占位行左右两端放
    // 「元书设置」「收起键盘」（见上方 functionToolbarLayout）；
    // 替换原来挂在字母键下滑手势上的行首/行尾/Tab/撤销/剪切/复制/粘贴/全选/清空/换行。
    + { toolbarLayout: functionToolbarLayout }
    + newFunctionToolbarButtons(isDark)
    + newFuncSettingsButton(isDark)
    + newFuncDismissButton(isDark)
    + basicStyle.newKeyboardBackgroundStyle(isDark)
    + basicStyle.newAlphabeticButtonBackgroundStyle(isDark, extraParams)
    + basicStyle.newAlphabeticButtonHintStyle(isDark)
    + basicStyle.newSystemButtonBackgroundStyle(isDark, extraParams)
    + (if isDark then {} else basicStyle.newBlueButtonBackgroundStyle(isDark, extraParams))
    + basicStyle.newAlphabeticHintBackgroundStyle(isDark, { cornerRadius: 10 })
    + newKeyLayout(isDark, isPortrait, addSemicolon)
    + basicStyle.newEnterButtonForegroundStyle(isDark, params.keyboard.enterButton.params)
    + (if isDark then {} else newAlphabeticEnterBlueTextStyles(isDark))
    + basicStyle.newCommitCandidateForegroundStyle(isDark, { text: '选定' })
    // Notifications
    + basicStyle.returnKeyboardTypeChangedNotification
    + (if isDark then {} else alphabeticKeyboardActionNotifications)
    + basicStyle.preeditChangedForSpaceButtonNotification,
}
