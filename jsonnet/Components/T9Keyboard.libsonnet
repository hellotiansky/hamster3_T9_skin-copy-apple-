local fonts = import '../Constants/Fonts.libsonnet';
local params = import '../Constants/Keyboard.libsonnet';
local colors = import '../Constants/Colors.libsonnet';
local basicStyle = import 'BasicStyle.libsonnet';
local preedit = import 'Preedit.libsonnet';
local toolbar = import 'Toolbar.libsonnet';
local utils = import 'Utils.libsonnet';

// 上滑角标（数字）放在键面正上方居中；下滑提示（目前只有 1 键的 ？）放在正下方居中，上下对称。
// 横屏按键较矮，上下两行稍微往外推，避免压到中间的字母。
local t9BadgeY(isPortrait) =
  if isPortrait then { top: 0.2, bottom: 0.8 } else { top: 0.18, bottom: 0.82 };

local createTopBadgeForegroundStyle(isDark, buttonParams={}, isPortrait=true) = {
  [buttonParams.name + 'BadgeForegroundStyle']:
    basicStyle.newAlphabeticButtonSwipeForegroundStyle(isDark, buttonParams.params + {
      center: { x: 0.5, y: t9BadgeY(isPortrait).top },
      fontSize: fonts.iPhone.button.doubleLabelSmallFontSize,
    }),
};

// 按键定义里有 swipeDownText（文字）或 swipeDownSystemImageName（图标，如 Tab）时生成下滑提示样式
local hasSwipeDownLabel(p) =
  std.objectHas(p, 'swipeDownText') || std.objectHas(p, 'swipeDownSystemImageName');

local createSwipeDownLabelForegroundStyle(isDark, buttonParams={}, isPortrait=true) =
  if hasSwipeDownLabel(buttonParams.params) then {
    [buttonParams.name + 'SwipeDownForegroundStyle']:
      basicStyle.newAlphabeticButtonSwipeForegroundStyle(
        isDark,
        (
          if std.objectHas(buttonParams.params, 'swipeDownSystemImageName') then
            { systemImageName: buttonParams.params.swipeDownSystemImageName }
          else
            { text: buttonParams.params.swipeDownText }
        )
        + {
          center: { x: 0.5, y: t9BadgeY(isPortrait).bottom },
          fontSize: fonts.iPhone.button.doubleLabelSmallFontSize,
        }
      ),
  } else {};

local createButtonForegroundStyle(isDark, buttonParams={}) = {
  [buttonParams.name + 'ForegroundStyle']:
    basicStyle.newAlphabeticButtonForegroundStyle(isDark, buttonParams.params),
};

// 行 / 列尺寸样式
local t9PinyinRowStyleName = 't9PinyinRowStyle';
local t9HorizontalCandidatesRowStyleName = 't9HorizontalCandidatesRowStyle';
local t9KeyRowStyleName = 't9KeyRowStyle';
local t9BottomLeftStyleName = 't9BottomLeftStyle';
local t9BottomCenterStyleName = 't9BottomCenterStyle';
local t9BottomRightStyleName = 't9BottomRightStyle';
local t9PinyinDividerRowStyleName = 't9PinyinDividerRowStyle';
local t9PinyinDividerName = 't9PinyinDivider';
local t9PinyinDividerBackgroundStyleName = 't9PinyinDividerBackgroundStyle';
local t9PinyinDividerSpacerRowStyleName = 't9PinyinDividerSpacerRowStyle';
local t9PinyinDividerSpacerName = 't9PinyinDividerSpacer';
local t9PinyinDividerSpacerBackgroundStyleName = 't9PinyinDividerSpacerBackgroundStyle';

local t9RowStyles(isPortrait) = {
  [t9KeyRowStyleName]: {
    size: { height: if isPortrait then 55.75 else 41 },
  },
  [t9BottomLeftStyleName]: {
    size: { width: { percentage: 0.2 } },
  },
  [t9BottomCenterStyleName]: {
    size: { width: { percentage: 0.6 } },
  },
  [t9BottomRightStyleName]: {
    size: { width: { percentage: 0.2 } },
  },
};

// 单个九键数字键
local t9Button(isDark, button, badge, fontSize, preeditState=false, showBadge=true, isPortrait=true) =
  basicStyle.newAlphabeticButton(
    button.name,
    isDark,
    button.params {
      foregroundStyleName:
        (
          if showBadge then
            [
              button.name + 'ForegroundStyle',
              badge.name + 'BadgeForegroundStyle',
            ]
          else
            [button.name + 'ForegroundStyle']
        )
        + (
          if hasSwipeDownLabel(button.params) then
            [button.name + 'SwipeDownForegroundStyle']
          else []
        ),
    }
    + {
      foregroundStyle:
        createButtonForegroundStyle(isDark, button {
          params: button.params { fontSize: fontSize },
        })
        + (
          if showBadge then
            createTopBadgeForegroundStyle(isDark, badge, isPortrait)
          else {}
        )
        + createSwipeDownLabelForegroundStyle(isDark, button, isPortrait),
    },
    needHint=false
  );

// iOS 17.6 风格九键布局
local alphabeticKeyboardLayout = {
  keyboardLayout: [
    // 第 1 行
    {
      HStack: {
        style: t9KeyRowStyleName,
        subviews: [
          {
            Cell: params.keyboard.numericButton.name,
          },
          {
            Cell: params.keyboard.t9OneButton.name,
          },
          {
            Cell: params.keyboard.t9TwoButton.name,
          },
          {
            Cell: params.keyboard.t9ThreeButton.name,
          },
          {
            Cell: params.keyboard.backspaceButton.name,
          },
        ],
      },
    },
    // 第 2 行
    {
      HStack: {
        style: t9KeyRowStyleName,
        subviews: [
          {
            Cell: params.keyboard.symbolicButton.name,
          },
          {
            Cell: params.keyboard.t9FourButton.name,
          },
          {
            Cell: params.keyboard.t9FiveButton.name,
          },
          {
            Cell: params.keyboard.t9SixButton.name,
          },
          {
            Cell: params.keyboard.t9RestInputButton.name,
          },
        ],
      },
    },
    // 第 3、4 行：确认键跨两行，0 在空格左侧，ABC 在左下
    {
      HStack: {
        subviews: [
          {
            VStack: {
              style: t9BottomLeftStyleName,
              subviews: [
                {
                  Cell: params.keyboard.abcSwitchButton.name,
                },
              ],
            },
          },
          {
            VStack: {
              style: t9BottomCenterStyleName,
              subviews: [
                {
                  HStack: {
                    subviews: [
                      {
                        Cell: params.keyboard.t9SevenButton.name,
                      },
                      {
                        Cell: params.keyboard.t9EightButton.name,
                      },
                      {
                        Cell: params.keyboard.t9NineButton.name,
                      },
                    ],
                  },
                },
                {
                  HStack: {
                    subviews: [
                      {
                        Cell: params.keyboard.t9ZeroButton.name,
                      },
                      {
                        Cell: params.keyboard.spaceButton.name,
                      },
                    ],
                  },
                },
              ],
            },
          },
          {
            VStack: {
              style: t9BottomRightStyleName,
              subviews: [
                {
                  Cell: params.keyboard.t9ConfirmButton.name,
                },
              ],
            },
          },
        ],
      },
    },
  ],
};


// 「1」键长按符号网格：苹果原生九键「，。？！」效果（字段 hintSymbolsGridStyle，写法取自元书官方皮肤示例）。
// 手指按住不移动松手＝按钮自身的点击动作（逗号）；拖到其他格子松手＝输入该格子的符号，替换掉逗号。
local newT9OneButtonSymbolsGrid(isDark=false) = {
  t9OneButtonGridStyle: {
    backgroundStyle: basicStyle.alphabeticHintBackgroundStyleName,
    selectedBackgroundStyle: 't9OneButtonGridSelectedStyle',
    insets: { top: 4, left: 4, right: 4, bottom: 4 },
    size: { width: 32, height: 38 },
    spacing: { horizontal: 2, vertical: 2 },
    moveStep: { horizontal: 24, vertical: 24 },
    moveThreshold: 8,
    offset: { x: 0, y: 0 },
    // 预选中第 0 格（逗号），与按钮自身默认点击动作一致
    selected: { col: 0, row: 0 },
    symbolRows: [
      ['t9OneButtonGridCell0', 't9OneButtonGridCell1', 't9OneButtonGridCell2', 't9OneButtonGridCell3'],
    ],
  },
  t9OneButtonGridSelectedStyle: utils.newGeometryStyle({
    cornerRadius: 6,
    normalColor: colors.blueButtonBackgroundColor,
    highlightColor: colors.blueButtonBackgroundColor,
  }, isDark),
  t9OneButtonGridCell0: { action: { symbol: '，' }, foregroundStyle: 't9OneButtonGridCell0Label' },
  t9OneButtonGridCell0Label: utils.newTextStyle({
    text: '，', fontSize: 18, normalColor: colors.standardCalloutForegroundColor, highlightColor: colors.standardCalloutForegroundColor,
  }, isDark),
  t9OneButtonGridCell1: { action: { symbol: '。' }, foregroundStyle: 't9OneButtonGridCell1Label' },
  t9OneButtonGridCell1Label: utils.newTextStyle({
    text: '。', fontSize: 18, normalColor: colors.standardCalloutForegroundColor, highlightColor: colors.standardCalloutForegroundColor,
  }, isDark),
  t9OneButtonGridCell2: { action: { symbol: '？' }, foregroundStyle: 't9OneButtonGridCell2Label' },
  t9OneButtonGridCell2Label: utils.newTextStyle({
    text: '？', fontSize: 18, normalColor: colors.standardCalloutForegroundColor, highlightColor: colors.standardCalloutForegroundColor,
  }, isDark),
  t9OneButtonGridCell3: { action: { symbol: '#' }, foregroundStyle: 't9OneButtonGridCell3Label' },
  t9OneButtonGridCell3Label: utils.newTextStyle({
    text: '#', fontSize: 18, normalColor: colors.standardCalloutForegroundColor, highlightColor: colors.standardCalloutForegroundColor,
  }, isDark),
};

local newKeyLayout(isDark=false, isPortrait=true) =
  local baseHeight = if isPortrait then params.keyboard.height.iPhone.portrait else params.keyboard.height.iPhone.landscape;
  local t9FontSize = if isPortrait then fonts.t9ButtonTextFontSize else fonts.t9ButtonLandscapeTextFontSize;
  local pinyinFontSize = if isPortrait then 20 else 17;

  {
    keyboardHeight: baseHeight,
    keyboardStyle: utils.newBackgroundStyle(style=basicStyle.keyboardBackgroundStyleName),
  }
  + alphabeticKeyboardLayout

  + t9RowStyles(isPortrait)

  // 「分隔」与字母键同字号（拼音栏单元格仍用 pinyinFontSize）
  + basicStyle.newT9OneButtonPreeditStyles(isDark, t9FontSize)

  // 「1」键长按符号网格（，。？！）
  + newT9OneButtonSymbolsGrid(isDark)

  // 数字键（1 键在预编辑状态显示「分隔」）
  + t9Button(isDark, params.keyboard.t9OneButton, params.keyboard.oneButton, t9FontSize, true, isPortrait=isPortrait)
  // 单独缩小「1」键主文字字号（全角 ，。？# 四个字符比字母组更宽，缩小字号让它们看起来紧凑一些；
  // 不影响上方数字角标、下方下滑提示，它们是独立的样式）
  + { t9OneButtonForegroundStyle+: { fontSize: 13 } }
  + t9Button(isDark, params.keyboard.t9TwoButton, params.keyboard.twoButton, t9FontSize, isPortrait=isPortrait)
  + t9Button(isDark, params.keyboard.t9ThreeButton, params.keyboard.threeButton, t9FontSize, isPortrait=isPortrait)
  + t9Button(isDark, params.keyboard.t9FourButton, params.keyboard.fourButton, t9FontSize, isPortrait=isPortrait)
  + t9Button(isDark, params.keyboard.t9FiveButton, params.keyboard.fiveButton, t9FontSize, isPortrait=isPortrait)
  + t9Button(isDark, params.keyboard.t9SixButton, params.keyboard.sixButton, t9FontSize, isPortrait=isPortrait)
  + t9Button(isDark, params.keyboard.t9SevenButton, params.keyboard.sevenButton, t9FontSize, isPortrait=isPortrait)
  + t9Button(isDark, params.keyboard.t9EightButton, params.keyboard.eightButton, t9FontSize, isPortrait=isPortrait)
  + t9Button(isDark, params.keyboard.t9NineButton, params.keyboard.nineButton, t9FontSize, isPortrait=isPortrait)

  // 左侧列 / 右侧列
  + basicStyle.newAlphabeticButton(
    params.keyboard.t9ZeroButton.name,
    isDark,
    {
      size: { width: '1/3' },
    } + params.keyboard.t9ZeroButton.params,
    needHint=false
  )
  + basicStyle.newSystemButton(
    params.keyboard.symbolicButton.name,
    isDark,
    params.keyboard.symbolicButton.params
  )
  + basicStyle.newSystemButton(
    params.keyboard.numericButton.name,
    isDark,
    params.keyboard.numericButton.params
  )
  // 删除键：上滑清空、下滑撤销（只用于九键）。键面只保留删除图标，不显示「清空」「撤销」角标，
  // 滑动时由下方的气泡提示（与 26 键删除键一致）。
  + basicStyle.newSystemButton(
    params.keyboard.t9BackspaceButton.name,
    isDark,
    params.keyboard.t9BackspaceButton.params,
  )

  // 九键删除键气泡：上滑弹「清空」、下滑弹「撤销」，点按不弹气泡（与 26 键删除键同一写法）。
  // 气泡底色作为滑动前景数组的第一层，hintStyle 本身不设 backgroundStyle / foregroundStyle。
  + {
    [params.keyboard.t9BackspaceButton.name]+: {
      hintStyle: params.keyboard.t9BackspaceButton.name + 'HintStyle',
    },
    [params.keyboard.t9BackspaceButton.name + 'HintStyle']: {
      size: { width: 60, height: 50 },
      swipeUpForegroundStyle: [
        basicStyle.alphabeticHintBackgroundStyleName,
        params.keyboard.t9BackspaceButton.name + 'SwipeUpHintForegroundStyle',
      ],
      swipeDownForegroundStyle: [
        basicStyle.alphabeticHintBackgroundStyleName,
        params.keyboard.t9BackspaceButton.name + 'SwipeDownHintForegroundStyle',
      ],
    },
    [params.keyboard.t9BackspaceButton.name + 'SwipeUpHintForegroundStyle']:
      basicStyle.newAlphabeticButtonHintStyle(isDark, { fontSize: 20 }) + { text: '清空' },
    [params.keyboard.t9BackspaceButton.name + 'SwipeDownHintForegroundStyle']:
      basicStyle.newAlphabeticButtonHintStyle(isDark, { fontSize: 20 }) + { text: '撤销' },
  }
  + basicStyle.newSystemButton(
    params.keyboard.t9RestInputButton.name,
    isDark,
    params.keyboard.t9RestInputButton.params
    + { foregroundStyle: basicStyle.kaomojiForegroundStyleNames(params.keyboard.t9RestInputButton.name) },
  )
  // 颜文字 ^_^ 三层文字（覆盖 newSystemButton 自动生成的同名前景样式）
  + basicStyle.newKaomojiForegroundStyles(
    params.keyboard.t9RestInputButton.name,
    isDark,
    params.keyboard.t9RestInputButton.kaomoji,
    isPortrait
  )
  // 打字中显示「重输」（由 t9RestInputButton 的 preediting 改写块引用）
  + {
    t9ResetInputButtonPreeditForegroundStyle: basicStyle.newTextSystemButtonForegroundStyle(isDark, { text: '重输' }),
  }
  + basicStyle.newSystemButton(
    params.keyboard.t9ConfirmButton.name,
    isDark,
    params.keyboard.t9ConfirmButton.params
    // 浅色：有内容且非换行类型时变蓝；深色始终灰色；空框禁用（Schema v2 states）
    + basicStyle.newEnterButtonStateParams(isDark)
  )

  // 底行：ABC（中/英） + 空格（选定）
  + basicStyle.newSystemButton(
    params.keyboard.abcSwitchButton.name,
    isDark,
    params.keyboard.abcSwitchButton.params,
  )
  + basicStyle.newAlphabeticButton(
    params.keyboard.spaceButton.name,
    isDark,
    params.keyboard.spaceButton.params,
    needHint=false
  );


// MARK: - 顶部区域（预编辑 + 拼音音节栏 + 候选词栏）
//
// 1) 防跳动：横向候选（常态）与纵向候选（展开态）顶部「音节栏 + 分隔线 + 间隔」
//    使用同一组行样式和同样的行高，容器 insets 统一为 0；常态各行高度之和恰好等于
//    toolbarHeight，不会被等比压缩，展开 / 收起时音节栏位置与高度完全不变。
// 2) 等高：T9、数字键盘、26 键都使用这一套顶部区域，三种键盘总高度一致，
//    来回切换时键盘不需要改变高度（避免落差感与连续切换卡顿），
//    在 T9 打字中切到其他键盘时候选词也有地方显示，不会叠到按键上。
local t9TopMetrics(isPortrait) = {
  preeditHeight: if isPortrait then 30 else 26,
  pinyinRowHeight: 31.5,  // 分隔线距键盘顶 31.5，与原生九键一致
  dividerHeight: 0.5,
  dividerSpacerHeight: if isPortrait then 3.5 else 4,  // 竖屏：分隔线到候选词行顶 3.5，第一行（含这段）48，其余行 44.5，与原生纵向候选一致
  candidatesRowHeight: if isPortrait then 44.5 else 36,  // 竖屏 44.5：横向候选词行、纵向候选每一行同高（原生约 45）
};

local t9TopZeroInsets = { top: 0, left: 0, bottom: 0, right: 0 };

local t9TopArea(isDark=false, isPortrait=true) =
  local m = t9TopMetrics(isPortrait);
  local t9Toolbar = toolbar.new(isDark);
  local pinyinFontSize = if isPortrait then 20 else 17;
  local t9CandidateTextFontSize = if isPortrait then 18 else 16;
  // 纵向候选展开态：每一行与横向候选词行等高，第一行正好落在横向候选词行的位置，
  // 展开 / 收起时第一行候选不会变高。可用高度 = 候选词行 + 按键区高度，
  // 按行高整除出行数，余下的高度放在底部留白。
  local keyboardHeight = if isPortrait then params.keyboard.height.iPhone.portrait else params.keyboard.height.iPhone.landscape;
  local verticalAreaHeight = m.candidatesRowHeight + keyboardHeight;
  // 竖屏 6 行、横屏 5 行，行高都与横向候选词行相同（按行高整除）；
  // 如果改成更多行导致行数 × 行高超出可用高度，行高改为按可用高度平分。
  local verticalRows = if isPortrait then 6 else std.floor(verticalAreaHeight / m.candidatesRowHeight);
  local verticalFitsNatural = verticalRows * m.candidatesRowHeight <= verticalAreaHeight;
  local verticalRowHeight = if verticalFitsNatural then m.candidatesRowHeight else verticalAreaHeight / verticalRows;
  local verticalBottomInset = if verticalFitsNatural then verticalAreaHeight - verticalRows * m.candidatesRowHeight else 0;
  // 常态与展开态共用的顶部三行
  local topRows = [
    {
      HStack: {
        style: t9PinyinRowStyleName,
        subviews: [{ Cell: params.keyboard.t9HorizontalSymbolsCollection.name }],
      },
    },
    {
      HStack: {
        style: t9PinyinDividerRowStyleName,
        subviews: [{ Cell: t9PinyinDividerName }],
      },
    },
    {
      HStack: {
        style: t9PinyinDividerSpacerRowStyleName,
        subviews: [{ Cell: t9PinyinDividerSpacerName }],
      },
    },
  ];

  preedit.new(isDark)
  + t9Toolbar
  + {
    // 拼音预览固定在顶部；工具栏区放「拼音候选栏 + 候选词栏」
    preeditHeight: m.preeditHeight,
    preeditStyle: {
      backgroundStyle: basicStyle.keyboardBackgroundStyleName,
      foregroundStyle: 't9PreeditForegroundStyle',
      insets: { left: 10, top: 2 },
    },
    t9PreeditForegroundStyle: utils.newTextStyle({
      normalColor: colors.standardButtonForegroundColor,
      fontSize: if isPortrait then 20 else 17,
    }, isDark),
    // 拼音栏与候选词栏之间的分割线，常态下也显示
    [t9PinyinDividerName]: {
      action: 'none',
      backgroundStyle: t9PinyinDividerBackgroundStyleName,
    },
    [t9PinyinDividerBackgroundStyleName]: utils.newGeometryStyle({
      normalColor: colors.t9PinyinDividerColor,
      highlightColor: colors.t9PinyinDividerColor,
    }, isDark),
    // 分隔线与候选词区域之间的透明间距
    [t9PinyinDividerSpacerName]: {
      action: 'none',
      backgroundStyle: t9PinyinDividerSpacerBackgroundStyleName,
    },
    [t9PinyinDividerSpacerBackgroundStyleName]: utils.newGeometryStyle({
      normalColor: '#00000000',
      highlightColor: '#00000000',
    }, isDark),
    // 拼音栏较窄、候选词栏较高，贴近 iOS 的「上窄下宽」；高度 = 各行之和
    toolbarHeight: m.pinyinRowHeight + m.dividerHeight + m.dividerSpacerHeight + m.candidatesRowHeight,
    horizontalCandidatesStyle: t9Toolbar.horizontalCandidatesStyle { insets: t9TopZeroInsets },
    verticalCandidatesStyle: t9Toolbar.verticalCandidatesStyle { insets: t9TopZeroInsets },
    // 行间横向分隔线与拼音栏下方的分隔线同色
    verticalCandidates: t9Toolbar.verticalCandidates {
      insets: { top: 0, left: 0, right: 0, bottom: verticalBottomInset },
      maxRows: verticalRows,
    } + utils.setColor('separatorColor', colors.t9PinyinDividerColor, isDark),
    // 每个候选单元格上下留白 =（行高 − 文字行高约 19）÷ 2，单元格自然高度正好等于行高，
    // 无论元书按行数平分还是按内容撑开，每一行都和第一行一样高。
    verticalCandidateStyle: t9Toolbar.verticalCandidateStyle {
      insets: { left: 6, right: 6, top: (verticalRowHeight - 19) / 2, bottom: (verticalRowHeight - 19) / 2 },
    },
    // 纵向候选右侧只保留一个「收回」键（与原生九键一致）：位置、宽度与横向候选栏的展开键相同，
    // 高度等于候选词行，无底色，图标大小与展开键一致
    t9VerticalReturnColumnStyle: { size: { width: t9Toolbar.expandButton.size.width } },
    t9VerticalReturnButton: {
      size: { height: m.candidatesRowHeight },
      action: t9Toolbar.verticalReturnButtonStyle.action,
      foregroundStyle: 't9VerticalReturnButtonForegroundStyle',
    },
    // 向上箭头，字号 17
    t9VerticalReturnButtonForegroundStyle: t9Toolbar.verticalReturnButtonStyleForegroundStyle {
      fontSize: 17,
    },
    // 横向候选栏展开键左侧的竖向细分隔线（收回键左侧不加，与原生一致）：宽同横向分隔线（0.5），上下各留 10
    t9ExpandButtonDivider: {
      size: { width: m.dividerHeight },
      action: 'none',
      backgroundStyle: 't9ExpandButtonDividerBackgroundStyle',
    },
    t9ExpandButtonDividerBackgroundStyle: utils.newGeometryStyle({
      insets: { top: 10, bottom: 10 },
      normalColor: colors.t9PinyinDividerColor,
      highlightColor: colors.t9PinyinDividerColor,
    }, isDark),
    horizontalCandidateStyle: t9Toolbar.horizontalCandidateStyle {
      textFontSize: t9CandidateTextFontSize,
    },
    // 行高（常态与展开态共用）
    [t9PinyinRowStyleName]: { size: { height: m.pinyinRowHeight } },
    [t9PinyinDividerRowStyleName]: { size: { height: m.dividerHeight } },
    [t9PinyinDividerSpacerRowStyleName]: { size: { height: m.dividerSpacerHeight } },
    [t9HorizontalCandidatesRowStyleName]: { size: { height: m.candidatesRowHeight } },
    // 横向拼音列表
    // 注意：实测元书的 t9HorizontalSymbols 不读取皮肤里的间距、宽度、字号等设置，
    // 音节间距由元书内部决定（interCellSpacing / maxColumns / cellStyle insets 修改均无效果）。
    [params.keyboard.t9HorizontalSymbolsCollection.name]:
      params.keyboard.t9HorizontalSymbolsCollection.params,
    horizontalCandidatesLayout: [
      {
        VStack: {
          subviews: topRows + [
            {
              HStack: {
                style: t9HorizontalCandidatesRowStyleName,
                subviews: [
                  { Cell: 'horizontalCandidates' },
                  { Cell: 't9ExpandButtonDivider' },
                  { Cell: 'expandButton' },
                ],
              },
            },
          ],
        },
      },
    ],
    // 展开全部候选时仍保留顶部九键拼音候选（与常态完全相同），便于继续点选/筛选拼音
    verticalCandidatesLayout: [
      {
        VStack: {
          subviews: topRows + [
            {
              HStack: {
                subviews: [
                  {
                    VStack: {
                      subviews: [{ Cell: 'verticalCandidates' }],
                    },
                  },
                  {
                    VStack: {
                      style: 't9VerticalReturnColumnStyle',
                      subviews: [
                        { Cell: 't9VerticalReturnButton' },
                        { Cell: t9PinyinDividerSpacerName },
                      ],
                    },
                  },
                ],
              },
            },
          ],
        },
      },
    ],
  }
  + basicStyle.newT9PinyinCellStyles(isDark, pinyinFontSize);



// MARK: - 常态工具栏（九键、数字键盘、26 键共用）
// 只在常态（未打字、还没有候选）显示，位于分隔线下方的候选词占位行（紧贴按键区上方）；
// 打字出现候选、展开纵向候选时由候选布局盖住，不遮挡拼音栏和候选词。
// 从左到右 8 个图标等宽排列（每个占 1/8）：
//   键盘菜单、行首、Tab、常用语、剪贴板、换行、行尾、收起键盘
// 键盘菜单 `#keyboardMenu`；常用语 / 剪贴板与键盘菜单里的同名子菜单一致（`#showPhraseView` /
// `#showPasteboardView`，需要开启「完全访问」）；粘贴为标准快捷指令 `#paste`；行首 / Tab / 换行 / 行尾的图标沿用 26 键原来的图标。
// 图标项写 systemImageName；也支持写 text 显示文字（字号 toolbarTextFontSize）。
// 背景用工具栏底色（几乎透明），图标融入工具栏；中间 6 个功能图标按下时弹气泡显示文字说明，
// 键盘菜单、收起键盘不弹气泡。
// 原来九键 2–9 键下滑的 Tab / 粘贴 / 换行 / 行首 / 行尾 / 全选 / 剪切 / 复制已全部去掉，
// 全选、复制、粘贴、剪切不再保留。
local toolbarIconWidth = { percentage: 0.125 };
// 工具栏图标 / 文字字号：比按键略小，不抢按键的视觉重心（原为图标 20、Tab 文字 17）
local toolbarIconFontSize = 17;
local toolbarTextFontSize = 15;
local t9SettingsButtonName = 't9SettingsButton';
local t9DismissButtonName = 't9DismissButton';
local toolbarFunctionIcons = [
  { name: 'toolbarLineStartButton', systemImageName: 'arrow.left.to.line', action: { shortcut: '#行首' }, hintText: '行首' },
  { name: 'toolbarTabButton', systemImageName: 'increase.indent', action: 'tab', hintText: 'Tab' },
  { name: 'toolbarPhraseButton', systemImageName: 'doc.plaintext', action: { shortcut: '#showPhraseView' }, hintText: '常用语' },
  { name: 'toolbarPasteboardButton', systemImageName: 'arrow.down.doc.fill', action: { shortcut: '#paste' }, hintText: '粘贴' },
  { name: 'toolbarNewlineButton', systemImageName: 'return.left', action: { shortcut: '#换行' }, hintText: '换行' },
  { name: 'toolbarLineEndButton', systemImageName: 'arrow.right.to.line', action: { shortcut: '#行尾' }, hintText: '行尾' },
];
local toolbarHintSize = { width: 56, height: 40 };

local newToolbarImageStyle(isDark, systemImageName, extra={}) =
  utils.newSystemImageStyle({
    systemImageName: systemImageName,
    normalColor: colors.toolbarButtonForegroundColor,
    highlightColor: colors.toolbarButtonHighlightedForegroundColor,
    fontSize: toolbarIconFontSize,
  } + extra, isDark);

// withHint：中间 6 个图标是否带按下气泡。数字键盘传 false：实测元书在数字键盘上显示
// 工具栏气泡时整块键盘区会变成空白（松手恢复），所以数字键盘工具栏不弹气泡。
local newToolbarButtons(isDark=false, withHint=true) =
  {
    // 键盘菜单：图标在格内略靠左（x 0.48），与改版前距键盘左边缘的位置一致
    [t9SettingsButtonName]: {
      size: { width: toolbarIconWidth },
      backgroundStyle: basicStyle.keyboardBackgroundStyleName,
      foregroundStyle: t9SettingsButtonName + 'ForegroundStyle',
      action: { shortcut: '#keyboardMenu' },
    },
    [t9SettingsButtonName + 'ForegroundStyle']:
      newToolbarImageStyle(isDark, 'circle.grid.3x3', { center: { x: 0.48, y: 0.5 } }),
    // 收起键盘：图标在格内略靠右（x 0.52），与改版前距键盘右边缘的位置一致
    [t9DismissButtonName]: {
      size: { width: toolbarIconWidth },
      backgroundStyle: basicStyle.keyboardBackgroundStyleName,
      foregroundStyle: t9DismissButtonName + 'ForegroundStyle',
      action: 'dismissKeyboard',
    },
    [t9DismissButtonName + 'ForegroundStyle']:
      newToolbarImageStyle(isDark, 'keyboard.chevron.compact.down', { center: { x: 0.52, y: 0.5 } }),
  }
  + std.foldl(
    function(acc, icon)
      acc + {
        [icon.name]: {
          size: { width: toolbarIconWidth },
          backgroundStyle: basicStyle.keyboardBackgroundStyleName,
          foregroundStyle: icon.name + 'ForegroundStyle',
          action: icon.action,
        } + (if withHint then { hintStyle: icon.name + 'HintStyle' } else {}),
        [icon.name + 'ForegroundStyle']:
          if std.objectHas(icon, 'text') then
            utils.newTextStyle({
              text: icon.text,
              fontSize: toolbarTextFontSize,
              normalColor: colors.toolbarButtonForegroundColor,
              highlightColor: colors.toolbarButtonHighlightedForegroundColor,
            }, isDark)
          else
            newToolbarImageStyle(isDark, icon.systemImageName),
      } + (if withHint then {
        [icon.name + 'HintStyle']: {
          size: toolbarHintSize,
          backgroundStyle: basicStyle.alphabeticHintBackgroundStyleName,
          foregroundStyle: icon.name + 'HintForegroundStyle',
        },
        [icon.name + 'HintForegroundStyle']: utils.newTextStyle({
          text: icon.hintText,
          fontSize: fonts.toolbarButtonTextFontSize,
          fontWeight: 'medium',
          normalColor: colors.standardCalloutForegroundColor,
        }, isDark),
      } else {}),
    toolbarFunctionIcons,
    {}
  );

// 常态工具栏布局：行结构、行高与打字时的横向候选完全相同，开始打字后位置不跳动。
// showDivider：九键显示拼音栏与候选词栏之间的分隔线（与 iOS 原生九键一致）；数字键盘、26 键不显示。
local newToolbarLayout(showDivider=true) = [
  {
    VStack: {
      subviews: [
        {
          HStack: {
            style: t9PinyinRowStyleName,
            subviews: [{ Cell: t9PinyinDividerSpacerName }],
          },
        },
        {
          HStack: {
            style: t9PinyinDividerRowStyleName,
            subviews: [{ Cell: if showDivider then t9PinyinDividerName else t9PinyinDividerSpacerName }],
          },
        },
        {
          HStack: {
            style: t9PinyinDividerSpacerRowStyleName,
            subviews: [{ Cell: t9PinyinDividerSpacerName }],
          },
        },
        {
          HStack: {
            style: t9HorizontalCandidatesRowStyleName,
            subviews: [{ Cell: t9SettingsButtonName }]
                      + [{ Cell: icon.name } for icon in toolbarFunctionIcons]
                      + [{ Cell: t9DismissButtonName }],
          },
        },
      ],
    },
  },
];

{
  // 顶部区域，供数字键盘、26 键复用，保证三种键盘总高度一致
  topArea: t9TopArea,
  // 常态工具栏（8 个图标），供数字键盘、26 键复用
  toolbarLayout: newToolbarLayout,
  toolbarButtons: newToolbarButtons,

  new(isDark=false, isPortrait=true):
    // 竖屏上下留白 3.4：按键行高 55.75，键面（含底部 1pt 阴影）约 50pt、上下排间隙约 6pt，与原生九键一致；
    // 只改九键，26 键和数字键盘仍用全局的 3。
    local insets =
      if isPortrait then
        params.keyboard.button.backgroundInsets.iPhone.portrait + { top: 3.4, bottom: 3.4 }
      else
        params.keyboard.button.backgroundInsets.iPhone.landscape;

    t9TopArea(isDark, isPortrait)
    // 常态工具栏：分隔线常显，下方一行 8 个图标（见上面 newToolbarLayout / newToolbarButtons）
    + { toolbarLayout: newToolbarLayout(true) }
    + newToolbarButtons(isDark)
    + basicStyle.newKeyboardBackgroundStyle(isDark)
    + basicStyle.newAlphabeticButtonBackgroundStyle(isDark, { insets: insets })
    + basicStyle.newAlphabeticButtonHintStyle(isDark)
    + basicStyle.newSystemButtonBackgroundStyle(isDark, { insets: insets })
    + (if isDark then {} else basicStyle.newBlueButtonBackgroundStyle(isDark, { insets: insets }))
    + basicStyle.newAlphabeticHintBackgroundStyle(isDark, { cornerRadius: 10 })
    + newKeyLayout(isDark, isPortrait)
    + basicStyle.newEnterButtonForegroundStyle(isDark, params.keyboard.enterButton.params)
    + (if isDark then {} else basicStyle.newBlueButtonForegroundStyle(isDark, params.keyboard.enterButton.params))
    + basicStyle.newCommitCandidateForegroundStyle(isDark, { text: '选定' }),
}
