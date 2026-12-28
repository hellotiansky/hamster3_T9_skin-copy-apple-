local colors = import '../Constants/Colors.libsonnet';
local fonts = import '../Constants/Fonts.libsonnet';
local keyboardParams = import '../Constants/Keyboard.libsonnet';
local utils = import 'Utils.libsonnet';

local buttonCornerRadius = 6;
// 按键底部 1pt 阴影边（与 iOS 原生键盘一致）；改成 0 即恢复扁平
local keyLowerEdgeHeight = 1;

local getKeyboardActionText(params={}, key='action', isUppercase=false) =
  if std.objectHas(params, 'text') then
    { text: params.text }
  else if std.objectHas(params, key) then
    local action = params[key];
    if std.type(action) == 'object' then
      if std.objectHas(action, 'character') then
        local text = if isUppercase then std.asciiUpper(action.character) else action.character;
        { text: text }
      else if std.objectHas(action, 'symbol') then
        local text = if isUppercase then std.asciiUpper(action.symbol) else action.symbol;
        { text: text }
      else
        {}
    else
      {}
  else
    {};

// 通用键盘背景样式
local keyboardBackgroundStyleName = 'keyboardBackgroundStyle';
local newKeyboardBackgroundStyle(isDark=false, params={}) = {
  [keyboardBackgroundStyleName]: utils.newGeometryStyle({
    normalColor: colors.keyboardBackgroundColor,
  } + params, isDark),
};

// 字母键按钮背景样式
local alphabeticButtonBackgroundStyleName = 'alphabeticButtonBackgroundStyle';
local newAlphabeticButtonBackgroundStyle(isDark=false, params={}) = {
  [alphabeticButtonBackgroundStyleName]: utils.newGeometryStyle({
    insets: keyboardParams.keyboard.button.backgroundInsets.iPhone.portrait,
    normalColor: colors.standardButtonBackgroundColor,
    highlightColor: colors.standardButtonHighlightedBackgroundColor,
    cornerRadius: buttonCornerRadius,
    // 底部 1pt 阴影边，贴近 iOS 原生键盘略带立体感的键帽
    normalLowerEdgeColor: colors.lowerEdgeOfButtonNormalColor,
    highlightLowerEdgeColor: colors.lowerEdgeOfButtonHighlightColor,
    lowerEdgeHeight: keyLowerEdgeHeight,
  } + params, isDark),
};

// 字母键按钮前景样式
local newAlphabeticButtonForegroundStyle(isDark=false, params={}) =
  if std.objectHas(params, 'systemImageName') then
    utils.newSystemImageStyle({
      normalColor: colors.standardButtonForegroundColor,
      highlightColor: colors.standardButtonHighlightedForegroundColor,
      fontSize: fonts.standardButtonImageFontSize,
    } + params, isDark)
  else if std.objectHas(params, 'assetImageName') then
    utils.newAssetImageStyle({
      normalColor: colors.standardButtonForegroundColor,
      highlightColor: colors.standardButtonHighlightedForegroundColor,
      fontSize: fonts.standardButtonImageFontSize,
    } + params, isDark)
  else
    utils.newTextStyle({
      normalColor: colors.standardButtonForegroundColor,
      highlightColor: colors.standardButtonHighlightedForegroundColor,
      fontSize: fonts.standardButtonTextFontSize,
    } + params, isDark) + getKeyboardActionText(params);

// 字母键按钮前景样式
local newAlphabeticButtonSwipeForegroundStyle(isDark=false, params={}) =
  if std.objectHas(params, 'systemImageName') then
    utils.newSystemImageStyle({
      normalColor: colors.labelColor.secondary,
      highlightColor: colors.labelColor.secondary,
      fontSize: fonts.standardButtonImageFontSize,
    } + params, isDark)
  else
    utils.newTextStyle({
      normalColor: colors.labelColor.secondary,
      highlightColor: colors.labelColor.secondary,
      fontSize: fonts.standardButtonTextFontSize,
    } + params, isDark) + getKeyboardActionText(params);

// 大写字母键按钮前景样式
local newAlphabeticButtonUppercaseForegroundStyle(isDark=false, params={}) =
  utils.newTextStyle({
    normalColor: colors.standardButtonForegroundColor,
    highlightColor: colors.standardButtonHighlightedForegroundColor,
    fontSize: fonts.standardButtonUppercasedTextFontSize,
  } + params, isDark);

// 字母提示背景样式
local alphabeticHintBackgroundStyleName = 'alphabeticHintBackgroundStyle';
local newAlphabeticHintBackgroundStyle(isDark=false, params={}) = {
  [alphabeticHintBackgroundStyleName]: utils.newGeometryStyle({
    normalColor: colors.standardCalloutBackgroundColor,
    normalBorderColor: colors.standardCalloutBorderColor,
    borderSize: 0.5,
  } + params, isDark),
};

// 字母提示前景样式
local newAlphabeticButtonHintStyle(isDark=false, params={}) =
  utils.newTextStyle({
    normalColor: colors.standardCalloutForegroundColor,
    fontSize: fonts.hintTextFontSize,
  } + params, isDark);

// 系统功能键按钮背景样式
local systemButtonBackgroundStyleName = 'systemButtonBackgroundStyle';
local newSystemButtonBackgroundStyle(isDark=false, params={}) = {
  [systemButtonBackgroundStyleName]: utils.newGeometryStyle({
    insets: keyboardParams.keyboard.button.backgroundInsets.iPhone.portrait,
    normalColor: colors.systemButtonBackgroundColor,
    highlightColor: colors.systemButtonHighlightedBackgroundColor,
    cornerRadius: buttonCornerRadius,
    // 底部 1pt 阴影边，贴近 iOS 原生键盘略带立体感的键帽
    normalLowerEdgeColor: colors.lowerEdgeOfButtonNormalColor,
    highlightLowerEdgeColor: colors.lowerEdgeOfButtonHighlightColor,
    lowerEdgeHeight: keyLowerEdgeHeight,
  } + params, isDark),
};

local enterButtonForegroundStyleName = 'enterButtonForegroundStyle';
local enterButtonDisabledForegroundStyleName = 'enterButtonDisabledForegroundStyle';
local newEnterButtonForegroundStyle(isDark=false, params={}) = {
  [enterButtonForegroundStyleName]: utils.newTextStyle({
    normalColor: colors.systemButtonForegroundColor,
    highlightColor: colors.systemButtonHighlightedForegroundColor,
    fontSize: fonts.systemButtonTextFontSize,
  } + params, isDark) + getKeyboardActionText(params),
  // 空框禁用回车时的文字：颜色淡化（v2 的 disabled 只拦截交互、不改外观，必须显式指定禁用样式）
  [enterButtonDisabledForegroundStyleName]: utils.newTextStyle({
    normalColor: colors.labelColor.tertiary,
    highlightColor: colors.labelColor.tertiary,
    fontSize: fonts.systemButtonTextFontSize,
  } + params, isDark) + getKeyboardActionText(params),
};

// 九键确认键「已上屏内容」蓝色样式
local blueButtonBackgroundStyleName = 'blueButtonBackgroundStyle';
local newBlueButtonBackgroundStyle(isDark=false, params={}) = {
  [blueButtonBackgroundStyleName]: utils.newGeometryStyle({
    insets: keyboardParams.keyboard.button.backgroundInsets.iPhone.portrait,
    normalColor: colors.blueButtonBackgroundColor,
    highlightColor: colors.blueButtonHighlightedBackgroundColor,
    cornerRadius: buttonCornerRadius,
    // 底部 1pt 阴影边，贴近 iOS 原生键盘略带立体感的键帽
    normalLowerEdgeColor: colors.lowerEdgeOfButtonNormalColor,
    highlightLowerEdgeColor: colors.lowerEdgeOfButtonHighlightColor,
    lowerEdgeHeight: keyLowerEdgeHeight,
  } + params, isDark),
};

// 回车 / 确认键蓝色状态下的白字：Schema v2 的 states 里 $returnKeyType 能正确取到回车类型，
// 打字中还会自动显示「确定」，不再需要按回车类型逐条生成 12 种固定文字样式。
local blueButtonForegroundStyleName = 'blueButtonForegroundStyle';
local newBlueButtonForegroundStyle(isDark=false, params={}) = {
  [blueButtonForegroundStyleName]: utils.newTextStyle({
    normalColor: colors.blueButtonForegroundColor,
    highlightColor: colors.blueButtonHighlightedForegroundColor,
    fontSize: fonts.systemButtonTextFontSize,
  } + params, isDark) + getKeyboardActionText(params),
};

// 回车 / 确认键状态（Schema v2，三种键盘共用）：
//   1. 浅色：输入框有内容（hasText，含未上屏编码）且回车类型不是「换行」(0) → 蓝色；
//      深色不变蓝；allowBlue=false 时同样不变蓝（目前三种键盘都使用默认 true）。
//   2. App 开启「空框禁用回车」(enablesReturnKeyAutomatically) 且当前为空（returnKeyEnabled: false）
//      → 禁用并淡化文字。必须写在最后：多条 states 后者覆盖前者，否则蓝色会盖住禁用态。
// 回车文字统一用 $returnKeyType，打字时元书会自动在「发送/换行…」和「确定」之间切换。
local enterBlueReturnKeyTypes = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];

local newEnterButtonStates(isDark=false, allowBlue=true) =
  (
    if isDark || !allowBlue then []
    else [
      {
        when: { hasText: true, returnKeyType: enterBlueReturnKeyTypes },
        backgroundStyle: blueButtonBackgroundStyleName,
        foregroundStyle: blueButtonForegroundStyleName,
      },
    ]
  )
  + [
    {
      when: { returnKeyEnabled: false },
      disabled: true,
      backgroundStyle: systemButtonBackgroundStyleName,
      foregroundStyle: enterButtonDisabledForegroundStyleName,
    },
  ];

// 回车 / 确认键的背景 / 前景 / states，各键盘生成回车键时合并到参数里
local newEnterButtonStateParams(isDark=false, allowBlue=true) = {
  backgroundStyle: systemButtonBackgroundStyleName,
  foregroundStyle: enterButtonForegroundStyleName,
  states: newEnterButtonStates(isDark, allowBlue),
};


// 文本文字系统功能键按钮前景样式
local newTextSystemButtonForegroundStyle(isDark=false, params={}) =
  utils.newTextStyle({
    normalColor: colors.systemButtonForegroundColor,
    highlightColor: colors.systemButtonHighlightedForegroundColor,
    fontSize: fonts.systemButtonTextFontSize,
  } + params, isDark);

local newImageSystemButtonForegroundStyle(isDark=false, params={}) =
  utils.newSystemImageStyle({
    normalColor: colors.systemButtonForegroundColor,
    highlightColor: colors.systemButtonHighlightedForegroundColor,
    fontSize: fonts.systemButtonImageFontSize,
  } + params, isDark);

local newAssetImageSystemButtonForegroundStyle(isDark=false, params={}) =
  utils.newAssetImageStyle({
    normalColor: colors.systemButtonForegroundColor,
    highlightColor: colors.systemButtonHighlightedForegroundColor,
    fontSize: fonts.systemButtonImageFontSize,
  } + params, isDark);


// 九键 Emoji 键的颜文字「^_^」：拆成左眼 ^、右眼 ^、嘴 _ 三层文字分别定位，
// 两个 ^ 能贴近嘴巴，比单个 '^_^' 字符串更紧凑（单个字符串无法调整字距）。
// spec 来自 Constants/Keyboard.libsonnet 的 t9RestInputButton.kaomoji。
local kaomojiForegroundStyleNames(name) = [
  name + 'ForegroundStyle',
  name + 'KaomojiRightEyeForegroundStyle',
  name + 'KaomojiMouthForegroundStyle',
];

local newKaomojiForegroundStyles(name, isDark=false, spec={}, isPortrait=true) =
  local offset = if isPortrait then spec.eyeOffsetX.portrait else spec.eyeOffsetX.landscape;
  local eye(x) = newTextSystemButtonForegroundStyle(isDark, {
    text: '^',
    fontSize: spec.eyeFontSize,
    center: { x: x, y: spec.eyeY },
  });
  {
    [name + 'ForegroundStyle']: eye(0.5 - offset),
    [name + 'KaomojiRightEyeForegroundStyle']: eye(0.5 + offset),
    [name + 'KaomojiMouthForegroundStyle']: newTextSystemButtonForegroundStyle(isDark, {
      text: '_',
      fontSize: spec.mouthFontSize,
      center: { x: 0.5, y: spec.mouthY },
    }),
  };

// Schema v2：把 v1 平铺在按键里的状态字段收进 uppercased / capsLocked / preediting 改写块。
// Constants/Keyboard.libsonnet 里仍沿用 uppercasedStateAction / preeditStateAction 等参数名，
// 只在这里转换成 v2 的输出格式；也可以直接传 preediting / states / disabled。
local nonEmpty(obj) = std.length(std.objectFields(obj)) > 0;

local newStateOverrides(params={}, uppercasedForegroundStyle=null) =
  local uppercased =
    (if std.objectHas(params, 'uppercasedStateAction') then { action: params.uppercasedStateAction } else {})
    + (
      if uppercasedForegroundStyle != null then { foregroundStyle: uppercasedForegroundStyle }
      else if std.objectHas(params, 'uppercasedStateForegroundStyle') then { foregroundStyle: params.uppercasedStateForegroundStyle }
      else {}
    );
  local capsLocked =
    if std.objectHas(params, 'capsLockedStateForegroundStyle') then { foregroundStyle: params.capsLockedStateForegroundStyle } else {};
  local preediting =
    (if std.objectHas(params, 'preeditStateAction') then { action: params.preeditStateAction } else {})
    + (if std.objectHas(params, 'preeditStateBackgroundStyle') then { backgroundStyle: params.preeditStateBackgroundStyle } else {})
    + (if std.objectHas(params, 'preeditStateForegroundStyle') then { foregroundStyle: params.preeditStateForegroundStyle } else {})
    + (if std.objectHas(params, 'preediting') then params.preediting else {});
  (if nonEmpty(uppercased) then { uppercased: uppercased } else {})
  + (if nonEmpty(capsLocked) then { capsLocked: capsLocked } else {})
  + (if nonEmpty(preediting) then { preediting: preediting } else {})
  + utils.extractProperties(params, ['states', 'disabled']);

local newAlphabeticButton(name, isDark=false, params={}, needHint=true) =
  {
    [name]: utils.newBackgroundStyle(style=alphabeticButtonBackgroundStyleName)
            + (
              if std.objectHas(params, 'foregroundStyleName') then
                { foregroundStyle: params.foregroundStyleName }
              else
                utils.newForegroundStyle(style=name + 'ForegroundStyle')
            )
            + newStateOverrides(
              params,
              if std.objectHas(params, 'uppercasedStateAction') then name + 'UppercaseForegroundStyle' else null
            )
            + (
              if needHint then
                utils.newForegroundStyle('hintStyle', name + 'HintStyle')
              else {

              }
            )
            + utils.extractProperties(
              params,
              [
                'size',
                'bounds',
                'action',
                'repeatAction',
                'swipeUpAction',
                'swipeDownAction',
                'swipeLeftAction',
                'swipeRightAction',
                'hintSymbolsGridStyle',
              ]
            ),
  }
  + (
    if std.objectHas(params, 'foregroundStyle') then
      params.foregroundStyle
    else
      { [name + 'ForegroundStyle']: newAlphabeticButtonForegroundStyle(isDark, params) }
  )
  + (
    if std.objectHas(params, 'uppercasedStateAction') then
      {

        [name + 'UppercaseForegroundStyle']: newAlphabeticButtonUppercaseForegroundStyle(isDark, params) + getKeyboardActionText(params, 'uppercasedStateAction'),
      }
    else {}
  )
  + (
    if needHint then
      {

        [name + 'HintStyle']:
          (
            if std.objectHas(params, 'hintStyle') then
              params.hintStyle
            else
              {}
          )
          + utils.newBackgroundStyle(style=alphabeticHintBackgroundStyleName)
          + utils.newForegroundStyle(style=name + 'HintForegroundStyle'),
        [name + 'HintForegroundStyle']: newAlphabeticButtonHintStyle(isDark, params) + getKeyboardActionText(params, isUppercase=true),
      }
    else
      {}
  );

local newSystemButton(name, isDark=false, params={}) =
  {
    [name]: (
              if std.objectHas(params, 'backgroundStyle') then
                { backgroundStyle: params.backgroundStyle }
              else
                utils.newBackgroundStyle(style=systemButtonBackgroundStyleName)

            )
            + (
              if std.objectHas(params, 'foregroundStyle') then
                { foregroundStyle: params.foregroundStyle }
              else
                utils.newForegroundStyle(style=name + 'ForegroundStyle')
            )
            + utils.extractProperties(
              params,
              [
                'size',
                'bounds',
                'action',
                'repeatAction',
                'swipeUpAction',
                'swipeDownAction',
                'swipeLeftAction',
                'swipeRightAction',
                'hintSymbolsGridStyle',
              ]
            )
            + newStateOverrides(params),
  }
  + {
    [name + 'ForegroundStyle']: (
      if std.objectHas(params, 'systemImageName') then
        newImageSystemButtonForegroundStyle(isDark, params)
      else if std.objectHas(params, 'assetImageName') then
        newAssetImageSystemButtonForegroundStyle(isDark, params)
      else
        newTextSystemButtonForegroundStyle(isDark, params) + getKeyboardActionText(params)
    ),
  };


// 空格键打字中显示「选定」（由 spaceButton 的 preediting 改写块引用）
local commitCandidateForegroundStyleName = 'commitCandidateForegroundStyle';

local newCommitCandidateForegroundStyle(isDark=false, params={}) = {
  [commitCandidateForegroundStyleName]: utils.newTextStyle({
    normalColor: colors.standardButtonForegroundColor,
    highlightColor: colors.standardButtonHighlightedForegroundColor,
    fontSize: fonts.systemButtonTextFontSize,
  } + params, isDark) + params,
};

// 九键横向拼音列表的单元格样式
local t9PinyinCellStyleName = 't9PinyinCellStyle';
local t9PinyinCellBackgroundStyleName = 't9PinyinCellBackgroundStyle';
local t9PinyinCellForegroundStyleName = 't9PinyinCellForegroundStyle';

local newT9PinyinCellStyles(isDark=false, fontSize=17) = {
  [t9PinyinCellStyleName]: {
    backgroundStyle: t9PinyinCellBackgroundStyleName,
    foregroundStyle: t9PinyinCellForegroundStyleName,
    // 控制九键拼音词组的横向间距（集合单元格内边距）
    insets: { left: 24, right: 24 },
  },
  [t9PinyinCellBackgroundStyleName]: utils.newGeometryStyle({
    normalColor: '#00000000',
    highlightColor: colors.labelColor.quaternary,
    cornerRadius: 6,
  }, isDark),
  [t9PinyinCellForegroundStyleName]: utils.newTextStyle({
    normalColor: colors.standardButtonForegroundColor,
    highlightColor: colors.standardButtonForegroundColor,
    fontSize: fontSize,
  }, isDark),
};

// 九键 1 键在预编辑（正在输入拼音）时显示为「分隔」（由 t9OneButton 的 preediting 改写块引用）
local t9SeparatorForegroundStyleName = 't9SeparatorForegroundStyle';

local newT9OneButtonPreeditStyles(isDark=false, fontSize=17) = {
  [t9SeparatorForegroundStyleName]: utils.newTextStyle({
    normalColor: colors.standardButtonForegroundColor,
    highlightColor: colors.standardButtonHighlightedForegroundColor,
    fontSize: fontSize,
    text: '分隔',
  }, isDark),
};


{
  keyboardBackgroundStyleName: keyboardBackgroundStyleName,
  newKeyboardBackgroundStyle: newKeyboardBackgroundStyle,

  alphabeticButtonBackgroundStyleName: alphabeticButtonBackgroundStyleName,
  newAlphabeticButtonBackgroundStyle: newAlphabeticButtonBackgroundStyle,

  newAlphabeticButtonForegroundStyle: newAlphabeticButtonForegroundStyle,
  newAlphabeticButtonSwipeForegroundStyle: newAlphabeticButtonSwipeForegroundStyle,

  newAlphabeticButtonUppercaseForegroundStyle: newAlphabeticButtonUppercaseForegroundStyle,

  alphabeticHintBackgroundStyleName: alphabeticHintBackgroundStyleName,
  newAlphabeticHintBackgroundStyle: newAlphabeticHintBackgroundStyle,

  newAlphabeticButtonHintStyle: newAlphabeticButtonHintStyle,

  systemButtonBackgroundStyleName: systemButtonBackgroundStyleName,
  newSystemButtonBackgroundStyle: newSystemButtonBackgroundStyle,

  newTextSystemButtonForegroundStyle: newTextSystemButtonForegroundStyle,
  newImageSystemButtonForegroundStyle: newImageSystemButtonForegroundStyle,

  newAlphabeticButton: newAlphabeticButton,
  getKeyboardActionText: getKeyboardActionText,

  newSystemButton: newSystemButton,
  kaomojiForegroundStyleNames: kaomojiForegroundStyleNames,
  newKaomojiForegroundStyles: newKaomojiForegroundStyles,

  enterButtonForegroundStyleName: enterButtonForegroundStyleName,
  enterButtonDisabledForegroundStyleName: enterButtonDisabledForegroundStyleName,
  newEnterButtonForegroundStyle: newEnterButtonForegroundStyle,
  newEnterButtonStateParams: newEnterButtonStateParams,
  commitCandidateForegroundStyleName: commitCandidateForegroundStyleName,
  newCommitCandidateForegroundStyle: newCommitCandidateForegroundStyle,

  // 回车 / 确认键蓝色样式（浅色有内容时使用）
  blueButtonBackgroundStyleName: blueButtonBackgroundStyleName,
  newBlueButtonBackgroundStyle: newBlueButtonBackgroundStyle,
  blueButtonForegroundStyleName: blueButtonForegroundStyleName,
  newBlueButtonForegroundStyle: newBlueButtonForegroundStyle,

  // 九键横向拼音列表
  t9PinyinCellStyleName: t9PinyinCellStyleName,
  newT9PinyinCellStyles: newT9PinyinCellStyles,

  // 九键 1 键「分隔」状态
  t9SeparatorForegroundStyleName: t9SeparatorForegroundStyleName,
  newT9OneButtonPreeditStyles: newT9OneButtonPreeditStyles,
}
