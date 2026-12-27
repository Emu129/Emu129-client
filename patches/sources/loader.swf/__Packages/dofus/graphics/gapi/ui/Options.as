class dofus.graphics.gapi.ui.Options extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   // Fenêtre d'options de Dofus Retro (EMU129-136) : les onglets Général, Affichage et Optimisations sont construits
   // depuis la table TABS, l'onglet Audio garde le symbole de core.swf, identique à celui du Retro
   var _btnClose;
   var _btnClose2;
   var _btnDefault;
   var _btnTabDisplay;
   var _btnTabGeneral;
   var _btnTabOptimization;
   var _btnTabSound;
   var _mcMask;
   var _mcPlacer;
   var _mcTabViewer;
   var _nContentHeight;
   var _oProviders;
   var _oRows;
   var _sCurrentTab;
   var _sbOptions;
   var _target;
   var _winBackground;
   var addToQueue;
   var api;
   var attachMovie;
   var createEmptyMovieClip;
   var getNextHighestDepth;
   var unloadThis;
   static var CLASS_NAME = "Options";
   static var SCROLL_BY = 20;
   static var TAB_NAMES = ["General","Sound","Display","Optimization"];
   static var TAB_TEXTS = {General:"OPTIONS_GENERAL",Sound:"OPTIONS_AUDIO",Display:"OPTIONS_DISPLAY",Optimization:"OPTIONS_OPTIMIZE"};
   static var TAB_X = 197;
   static var TAB_Y = 102;
   static var TAB_WIDTH = 90.5;
   static var TAB_HEIGHT = 24.3;
   static var CHECK_X = 10;
   static var LABEL_X = 31;
   static var SUB_OFFSET_X = 10;
   static var CHECK_SIZE = 12;
   static var CHECK_OFFSET_Y = 4;
   static var LABEL_WIDTH = 310;
   static var ROW_HEIGHT = 20;
   static var TITLE_HEIGHT = 19;
   static var TITLE_GAP = 5;
   static var COMBO_LABEL_WIDTH = 121;
   static var COMBO_X = 137;
   static var COMBO_WIDTH = 200;
   static var COMBO_HEIGHT = 20;
   static var SUB_COMBO_X = 147;
   static var SUB_COMBO_WIDTH = 190;
   static var SLIDER_X = 208;
   static var SLIDER_HEIGHT = 15;
   static var SLIDER_VALUE_X = 283;
   static var TREE_X = 16;
   static var TREE_COLOR = 5327420;
   static var HELP_X = 325;
   static var HELP_SIZE = 13.2;
   static var BOTTOM_MARGIN = 20;
   static var SPELL_ICONS_TITLE_TEXT = "Icônes de sorts";
   static var SPELL_ICONS_REMASTERED_TEXT = "Par défaut";
   static var SPELL_ICONS_CONTRAST_TEXT = "Contrasté";
   static var SPELL_ICONS_CLASSIC_TEXT = "Classique (Noir et blanc)";
   static var ASSETS_PACK_TITLE_TEXT = "Pack graphique et sonore";
   static var ASSETS_PACK_REMASTERED_TEXT = "Remastered";
   static var ASSETS_PACK_CLASSIC_TEXT = "Classique";
   static var ASSETS_PACK_RESTART_TEXT = "Le nouveau pack sera utilisé au prochain lancement du jeu.";
   // Lignes de chaque onglet, dans l'ordre du Retro. sub : dépend de la ligne au-dessus ; inverted : la case dit le contraire de l'option
   static var TABS = {
      General:[
         {type:"buttons",buttons:[{name:"ClearCache",text:"CLEAR_CACHE",x:10,width:145},{name:"Shortcuts",text:"KEYBORD_SHORTCUT",x:166,width:145}]},
         {type:"title",text:"MAP"},
         {type:"check",option:"Grid",text:"OPTION_GRID"},
         {type:"check",option:"Transparency",text:"OPTION_TRANSPARENCY"},
         {type:"check",option:"MapInfos",text:"OPTION_MAPINFOS"},
         {type:"title",text:"FIGHT"},
         {type:"check",option:"SpriteInfos",text:"OPTION_SPRITEINFOS"},
         {type:"check",option:"SpriteMove",text:"OPTION_SPRITEMOVE",sub:true},
         {type:"check",option:"ShowFixRes",text:"OPTION_SPRITE_FIX_RES",sub:true},
         {type:"check",option:"Buff",text:"OPTION_BUFF"},
         {type:"check",option:"AdvancedLineOfSight",text:"OPTION_LINEOFSIGHT"},
         {type:"check",option:"RemindTurnTime",text:"OPTION_REMINDTURN"},
         {type:"check",option:"ViewHPAsBar",text:"OPTION_VIEW_HP_AS_BAR"},
         {type:"check",option:"AnimateHPBar",text:"OPTION_ANIMATE_HP_BAR",sub:true},
         {type:"check",option:"RightClickToCast",text:"OPTION_RIGHT_CLICK_TO_CAST"},
         {type:"check",option:"GlowOnCurrentPlayer",text:"OPTION_GLOWONCURRENTPLAYER"},
         {type:"check",option:"TargetCellOnly",text:"OPTION_TARGET_CELL_ONLY"},
         {type:"title",text:"SECURITY_SHORTCUT"},
         {type:"check",option:"AskForWrongCraft",text:"OPTION_WRONG_CRAFT_CONFIRM"},
         {type:"title",text:"INTERFACE_WORD"},
         {type:"check",option:"MovableBar",text:"OPTION_MOVABLEBAR"},
         {type:"slider",option:"MovableBarSize",text:"OPTION_MOVABLEBARSIZE",min:1,max:9,markers:9,width:70,sub:true},
         {type:"check",option:"HideSpellBar",text:"OPTION_SPELLBAR",sub:true},
         {type:"check",option:"CharacterPreview",text:"OPTION_CHARACTERPREVIEW"},
         {type:"check",option:"HideInventoryItemsCornerIcon",text:"OPTION_HIDE_ITEM_CORNER_ICON"},
         {type:"check",option:"ConfirmDropItem",text:"OPTION_CONFIRM_DROPITEM"},
         {type:"check",option:"SeeAllSpell",text:"UI_OPTION_SEEALLSPELL",inverted:true},
         {type:"check",option:"TimestampInChat",text:"OPTION_USE_CHATTIMESTAMP"},
         {type:"check",option:"ViewDicesDammages",text:"OPTION_VIEW_DICES_DAMMAGES"},
         {type:"check",option:"DisplayAchievementButton",text:"OPTION_ACHIEVEMENTBUTTON"},
         {type:"check",option:"BannerLayoutLocked",text:"LOCK_BANNER_LAYOUT"},
         {type:"buttons",buttons:[{name:"ResetBanner",text:"RESET_BANNER_LAYOUT",x:10,width:145}]},
         {type:"title",text:"MISC_WORD"},
         {type:"check",option:"BannerShortcuts",text:"OPTION_BANNERSHORTCUTS"},
         {type:"check",option:"CensorshipFilter",text:"OPTION_CENSORSHIP_FILTER"},
         {type:"check",option:"AutoHideSmileys",text:"OPTION_AUTOHIDESMILEYS"},
         {type:"check",option:"UseSpeakingItems",text:"OPTION_USE_SPEAKINGITEMS"},
         {type:"check",option:"DisplayingFreshTips",text:"OPTION_TUTORIALTIPS",button:{name:"ResetTips",text:"REINIT_WORD",x:212,width:79}}
      ],
      Display:[
         {type:"title",label:SPELL_ICONS_TITLE_TEXT},
         {type:"combo",option:"RemasteredSpellIconsPack"},
         {type:"title",label:ASSETS_PACK_TITLE_TEXT},
         {type:"combo",option:"AssetsPack"},
         {type:"title",text:"OPTION_TITLE_SCREEN"},
         {type:"combo",option:"DefaultQuality",text:"OPTION_DEFAULTQUALITY"},
         {type:"combo",option:"DisplayStyle",text:"OPTION_DISPLAYSTYLE"},
         {type:"title",text:"MAP"},
         {type:"check",option:"NightMode",text:"OPTION_NIGHT_MODE"},
         {type:"check",option:"Aura",text:"OPTION_AURA"},
         {type:"title",text:"FIGHT"},
         {type:"check",option:"ChatEffects",text:"OPTION_CHATEFFECTS"},
         {type:"check",option:"StringCourse",text:"OPTION_STRINGCOURSE"},
         {type:"check",option:"SeeDamagesColor",text:"UI_OPTION_SEEDAMAGESCOLOR"},
         {type:"check",option:"ColorfulTactic",text:"OPTION_COLORFULTACTIC"},
         {type:"check",option:"PointsOverHead",text:"OPTION_POINTSOVERHEAD"},
         {type:"combo",option:"StylePoint",text:"OPTION_POINTS_STYLE",sub:true},
         {type:"check",option:"RegroupDamage",text:"OPTION_REGROUP_DAMAGE",sub:true}
      ],
      Optimization:[
         {type:"title",text:"MAP"},
         {type:"check",option:"ViewAllMonsterInGroup",text:"OPTION_VIEWALLMONSTERINGROUP"},
         {type:"slider",option:"CreaturesMode",text:"OPTION_CREATURESMODE",min:5,max:50,markers:10,width:60,infinite:true},
         {type:"title",text:"INTERFACE_WORD"},
         {type:"check",option:"HideSpritesUIFullscreen",text:"OPTION_HIDE_SPRITES_UI_FULLSCREEN"},
         {type:"title",text:"OPTIONS_INACTIVE_WINDOW"},
         {type:"check",option:"EnableAntiLag",text:"OPTION_ENABLE_ANTILAG",help:"OPTION_TOOLTIP_ANTILAG"},
         {type:"check",option:"AntiLagForeground",text:"OPTION_ANTILAG_FOREGROUND",sub:true},
         {type:"check",option:"AntiLagHideSpellAnimation",text:"OPTION_ANTILAG_SPELL_ANIMATION"},
         {type:"check",option:"AntiLagHideHit",text:"OPTION_ANTILAG_HIT"},
         {type:"check",option:"AntiLagHideCriticalHit",text:"OPTION_ANTILAG_CRITICAL_HIT"},
         {type:"check",option:"AntiLagHideDie",text:"OPTION_ANTILAG_DIE"},
         {type:"check",option:"AntiLagHideStringCourse",text:"OPTION_ANTILAG_STRING_COURSE"},
         {type:"check",option:"AntiLagHidePoints",text:"OPTION_ANTILAG_POINTS"},
         {type:"check",option:"AntiLagHideTimeline",text:"OPTION_ANTILAG_TIMELINE"},
         {type:"check",option:"AntiLagHideSpritesFight",text:"OPTION_ANTILAG_SPRITE_FIGHT"},
         {type:"check",option:"AntiLagHideEmotes",text:"OPTION_ANTILAG_EMOTES"},
         {type:"check",option:"AntiLagOptimizeMovement",text:"OPTION_ANTILAG_MOVEMENT"},
         {type:"check",option:"AntiLagHideSpritesExceptPartyMembers",text:"OPTION_ANTILAG_HIDE_EXCEPT_PARTY"},
         {type:"check",option:"AntiLagHideMerchants",text:"OPTION_ANTILAG_HIDE_MERCHANT"},
         {type:"check",option:"AntiLagHideChildMonsters",text:"OPTION_ANTILAG_HIDE_EXCEPT_MAIN_MONSTER"}
      ]
   };
   // Contrôles du symbole Audio de core.swf
   static var SOUND_CHECKS = {_btnMuteMusic:"AudioMusicMute",_btnMuteSounds:"AudioEffectMute",_btnMuteEnvironment:"AudioEnvMute",_btnGuildMessageSound:"GuildMessageSound",_btnStartTurnSound:"StartTurnSound",_btnAchievementSound:"AchievementSound"};
   static var SOUND_SLIDERS = {_vsMusic:"AudioMusicVol",_vsSounds:"AudioEffectVol",_vsEnvironment:"AudioEnvVol"};
   static var SOUND_TEXTS = {_lblMusic:"MUSICS",_lblSounds:"SOUNDS",_lblEnvironment:"ENVIRONMENT",_lblGuildMessageSound:"OPTION_GUILDMESSAGESOUND",_lblStartTurnSound:"OPTION_STARTTURNSOUND"};
   function Options()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
      var isWindowsPlayer = System.capabilities.playerType == "StandAlone" && System.capabilities.os.indexOf("Windows") != -1;
      var suffix = !isWindowsPlayer ? "" : "_RES";
      var styles = new ank.utils.ExtendedArray();
      styles.push({label:this.api.lang.getText("DISPLAYSTYLE_NORMAL"),value:"normal"});
      if(System.capabilities.screenResolutionY > 950 || isWindowsPlayer)
      {
         styles.push({label:this.api.lang.getText("DISPLAYSTYLE_MEDIUM" + suffix),value:"medium"});
      }
      styles.push({label:this.api.lang.getText("DISPLAYSTYLE_MAXIMIZED" + suffix),value:"maximized"});
      var qualities = new ank.utils.ExtendedArray();
      qualities.push({label:this.api.lang.getText("QUALITY_LOW"),value:"low"});
      qualities.push({label:this.api.lang.getText("QUALITY_MEDIUM"),value:"medium"});
      qualities.push({label:this.api.lang.getText("QUALITY_HIGH"),value:"high"});
      qualities.push({label:this.api.lang.getText("QUALITY_BEST"),value:"best"});
      var icons = new ank.utils.ExtendedArray();
      icons.push({label:SPELL_ICONS_REMASTERED_TEXT,value:"remastered"});
      icons.push({label:SPELL_ICONS_CONTRAST_TEXT,value:"contrast"});
      icons.push({label:SPELL_ICONS_CLASSIC_TEXT,value:"classic"});
      var packs = new ank.utils.ExtendedArray();
      packs.push({label:ASSETS_PACK_REMASTERED_TEXT,value:"remastered"});
      packs.push({label:ASSETS_PACK_CLASSIC_TEXT,value:"classic"});
      var points = new ank.utils.ExtendedArray();
      points.push({label:this.api.lang.getText("PACK_STYLE_POINT_0"),value:false});
      points.push({label:this.api.lang.getText("PACK_STYLE_POINT_1"),value:true});
      this._oProviders = {DisplayStyle:styles,DefaultQuality:qualities,RemasteredSpellIconsPack:icons,AssetsPack:packs,StylePoint:points};
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.createTabs});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.setCurrentTab,params:["General"]});
   }
   function createTabs()
   {
      // Quatre onglets dans la largeur des trois de core.swf
      this.attachMovie("Button","_btnTabOptimization",this.getNextHighestDepth(),{styleName:"MiddleBrownTabButton",backgroundUp:"ButtonTabUp",backgroundDown:"ButtonTabDown",toggle:true,selected:true,label:"",icon:"",_y:TAB_Y});
      var i = 0;
      while(i < TAB_NAMES.length)
      {
         var tab = this["_btnTab" + TAB_NAMES[i]];
         tab._x = TAB_X + i * TAB_WIDTH;
         tab.setSize(TAB_WIDTH,TAB_HEIGHT);
         i = i + 1;
      }
   }
   function initTexts()
   {
      this._winBackground.title = this.api.lang.getText("OPTIONS");
      this._btnClose2.label = this.api.lang.getText("CLOSE");
      this._btnDefault.label = this.api.lang.getText("DEFAUT");
      var i = 0;
      while(i < TAB_NAMES.length)
      {
         this["_btnTab" + TAB_NAMES[i]].label = this.api.lang.getText(TAB_TEXTS[TAB_NAMES[i]]);
         i = i + 1;
      }
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnClose2.addEventListener("click",this);
      this._btnDefault.addEventListener("click",this);
      var i = 0;
      while(i < TAB_NAMES.length)
      {
         this["_btnTab" + TAB_NAMES[i]].addEventListener("click",this);
         i = i + 1;
      }
      this._sbOptions.addEventListener("scroll",this);
      this.api.kernel.OptionsManager.addEventListener("optionChanged",this);
      ank.utils.MouseEvents.addListener(this);
   }
   function setCurrentTab(sNewTab)
   {
      this.closeLists();
      var oldTab = this["_btnTab" + this._sCurrentTab];
      var newTab = this["_btnTab" + sNewTab];
      oldTab.selected = true;
      oldTab.enabled = true;
      newTab.selected = false;
      newTab.enabled = false;
      this._sCurrentTab = sNewTab;
      this._sbOptions.scrollPosition = 0;
      this.updateCurrentTabInformations();
   }
   function updateCurrentTabInformations()
   {
      this._mcTabViewer.removeMovieClip();
      this._oRows = new Object();
      var position = {_x:this._mcPlacer._x,_y:this._mcPlacer._y};
      if(this._sCurrentTab == "Sound")
      {
         this.attachMovie("OptionsSoundContent","_mcTabViewer",this.getNextHighestDepth(),position);
         this._nContentHeight = this._mcTabViewer._height;
         this.addToQueue({object:this,method:this.initSoundTab});
      }
      else
      {
         this.createEmptyMovieClip("_mcTabViewer",this.getNextHighestDepth());
         this._mcTabViewer._x = position._x;
         this._mcTabViewer._y = position._y;
         this.createRows(TABS[this._sCurrentTab]);
         this.addToQueue({object:this,method:this.initRows});
      }
      this._mcTabViewer.setMask(this._mcMask);
      this.updateScrollBar();
   }
   function updateScrollBar()
   {
      var hidden = this._nContentHeight - this._mcPlacer._height;
      this._sbOptions._visible = hidden > 0;
      if(hidden > 0)
      {
         this._sbOptions.min = 0;
         this._sbOptions.max = hidden;
         this._sbOptions.page = hidden / 2;
      }
   }
   function initSoundTab()
   {
      var tab = this._mcTabViewer;
      for(var label in SOUND_TEXTS)
      {
         tab[label].text = this.api.lang.getText(SOUND_TEXTS[label]);
      }
      // Absent du symbole du 1.29 (EMU129-62)
      this.createControl("Button","_btnAchievementSound",tab._btnStartTurnSound._x,2 * tab._btnStartTurnSound._y - tab._btnGuildMessageSound._y,CHECK_SIZE,CHECK_SIZE,{styleName:"WhiteCheckButton",backgroundUp:"ButtonCheckUp",backgroundDown:"ButtonCheckDown",toggle:true,radio:false,label:"",icon:""});
      this.createLabel("_lblAchievementSound",tab._lblStartTurnSound._x,2 * tab._lblStartTurnSound._y - tab._lblGuildMessageSound._y,LABEL_WIDTH,"BrownLeftSmallLabel",this.api.lang.getText("OPTION_ACHIEVEMENTSOUND"));
      for(var check in SOUND_CHECKS)
      {
         this._oRows[SOUND_CHECKS[check]] = {type:"check",option:SOUND_CHECKS[check],control:tab[check]};
         tab[check].addEventListener("click",this);
      }
      for(var slider in SOUND_SLIDERS)
      {
         this._oRows[SOUND_SLIDERS[slider]] = {type:"volume",option:SOUND_SLIDERS[slider],control:tab[slider]};
         tab[slider].addEventListener("change",this);
      }
      this.showOptions();
   }
   function createRows(aRows)
   {
      var y = 1;
      var parentY = 0;
      var i = 0;
      while(i < aRows.length)
      {
         var row = aRows[i];
         if(row.type == "title")
         {
            y += i != 0 ? TITLE_GAP : 0;
            this.createLabel("_lblTitle" + i,CHECK_X - 4,y,250,"BrownLeftSmallBoldLabel",row.label == undefined ? this.api.lang.getText(row.text) : row.label);
            y += TITLE_HEIGHT;
         }
         else if(row.type == "buttons")
         {
            var j = 0;
            while(j < row.buttons.length)
            {
               this.createButton(row.buttons[j],y + 3,20,"OrangeWhiteBorderButton");
               j = j + 1;
            }
            y += ROW_HEIGHT + 3;
         }
         else
         {
            if(row.sub)
            {
               this.drawTree(parentY,y,row.type == "check" ? 18 : 39);
            }
            else
            {
               parentY = y;
            }
            this.createOptionRow(row,y);
            y += row.type == "combo" ? COMBO_HEIGHT + 3 : ROW_HEIGHT;
         }
         i = i + 1;
      }
      this._nContentHeight = y + BOTTOM_MARGIN;
   }
   function createOptionRow(oRow, y)
   {
      var offset = !oRow.sub ? 0 : SUB_OFFSET_X;
      var text = this.api.lang.getText(oRow.text);
      var control;
      switch(oRow.type)
      {
         case "check":
            control = this.createControl("Button","_btn" + oRow.option,CHECK_X + offset,y + CHECK_OFFSET_Y,CHECK_SIZE,CHECK_SIZE,{styleName:"WhiteCheckButton",backgroundUp:"ButtonCheckUp",backgroundDown:"ButtonCheckDown",toggle:true,radio:false,label:"",icon:""});
            this.createLabel("_lbl" + oRow.option,LABEL_X + offset,y,(oRow.button == undefined ? LABEL_WIDTH : oRow.button.x - LABEL_X) - offset,"BrownLeftSmallLabel",text);
            if(oRow.button != undefined)
            {
               this.createButton(oRow.button,y + 2,16,"OrangeButton");
            }
            if(oRow.help != undefined)
            {
               this.createHelp(oRow.help,y + 3);
            }
            break;
         case "slider":
            this.createLabel("_lbl" + oRow.option,!oRow.sub ? CHECK_X : LABEL_X + offset,y,SLIDER_X - (!oRow.sub ? CHECK_X : LABEL_X + offset),"BrownLeftSmallLabel",text);
            control = this.createControl("VolumeSlider","_vs" + oRow.option,SLIDER_X,y,oRow.width,SLIDER_HEIGHT,{styleName:"OrangeVolumeSlider",markerCount:oRow.markers,markerSkin:"VolumeSliderMarkerDefault",markerWidthRatio:0.7,min:oRow.min,max:oRow.max,value:oRow.min});
            this.createLabel("_lblValue" + oRow.option,SLIDER_VALUE_X,y,55,"BrownLeftSmallLabel","");
            break;
         case "combo":
            var x = CHECK_X;
            var width = COMBO_WIDTH + 60;
            if(oRow.text != undefined)
            {
               x = !oRow.sub ? COMBO_X : SUB_COMBO_X;
               width = !oRow.sub ? COMBO_WIDTH : SUB_COMBO_WIDTH;
               this.createLabel("_lbl" + oRow.option,!oRow.sub ? CHECK_X : LABEL_X + offset,y,x - CHECK_X - offset,"BrownLeftSmallLabel",text);
            }
            control = this.createControl("ComboBox","_cb" + oRow.option,x,y,width,COMBO_HEIGHT,{styleName:"OrangeComboBox",background:"ComboBoxNormal",buttonBackgroundUp:"ButtonTransparentUp",buttonBackgroundDown:"ButtonTransparentUp",buttonIcon:"ComboBoxButtonNormalIcon",buttonWidth:20,cellRenderer:"DefaultCellRenderer",isButtonLeft:false,labelLeftMargin:4,labelRightMargin:0,labelTopMargin:0,labelBottomMargin:0,listLeftMargin:4,listRightMargin:4,mcListParent:"this._parent._parent",rowCount:4,rowHeight:20});
         default:
      }
      this._oRows[oRow.option] = {type:oRow.type,option:oRow.option,inverted:oRow.inverted == true,infinite:oRow.infinite == true,width:oRow.width,control:control};
   }
   function createControl(sLink, sName, x, y, nWidth, nHeight, oParams)
   {
      oParams._x = x;
      oParams._y = y;
      oParams.enabled = true;
      var control = this._mcTabViewer.attachMovie(sLink,sName,this._mcTabViewer.getNextHighestDepth(),oParams);
      control.setSize(nWidth,nHeight);
      return control;
   }
   function createLabel(sName, x, y, nWidth, sStyle, sText)
   {
      this.createControl("Label",sName,x,y,nWidth,ROW_HEIGHT,{styleName:sStyle,text:sText});
   }
   function createButton(oButton, y, nHeight, sStyle)
   {
      this.createControl("Button","_btn" + oButton.name,oButton.x,y,oButton.width,nHeight,{styleName:sStyle,backgroundUp:"ButtonNormalUp",backgroundDown:"ButtonNormalDown",toggle:false,radio:false,icon:"",label:this.api.lang.getText(oButton.text)}).addEventListener("click",this);
   }
   function createHelp(sTextKey, y)
   {
      var icon = this._mcTabViewer.attachMovie("QuestionMark","_mcHelp",this._mcTabViewer.getNextHighestDepth(),{_x:HELP_X,_y:y});
      icon._width = icon._height = HELP_SIZE;
      var ref = this;
      icon.onRollOver = function()
      {
         ref.api.ui.showTooltip(ref.api.lang.getText(sTextKey),this,-20);
      };
      icon.onRollOut = icon.onReleaseOutside = function()
      {
         ref.api.ui.hideTooltip();
      };
      icon.useHandCursor = false;
   }
   function drawTree(nParentY, y, nEndX)
   {
      var middle = y + ROW_HEIGHT / 2;
      this._mcTabViewer.lineStyle(1,TREE_COLOR,100);
      this._mcTabViewer.moveTo(TREE_X,nParentY + CHECK_OFFSET_Y + CHECK_SIZE + 2);
      this._mcTabViewer.lineTo(TREE_X,middle);
      this._mcTabViewer.lineTo(nEndX,middle);
   }
   function initRows()
   {
      for(var option in this._oRows)
      {
         var row = this._oRows[option];
         switch(row.type)
         {
            case "check":
               row.control.addEventListener("click",this);
               break;
            case "slider":
               // Le composant reprend sa taille d'origine en s'initialisant
               row.control.setSize(row.width,SLIDER_HEIGHT);
               row.control.redraw();
               row.control.addEventListener("change",this);
               break;
            case "combo":
               row.control.dataProvider = this._oProviders[option];
               row.control.addEventListener("itemSelected",this);
            default:
         }
      }
      this._mcTabViewer._btnShortcuts.enabled = this.api.ui.getUIComponent("Banner") != undefined;
      this.showOptions();
   }
   function showOptions()
   {
      for(var option in this._oRows)
      {
         this.showOption(option,this.api.kernel.OptionsManager.getOption(option));
      }
   }
   function showOption(sOption, mValue)
   {
      var row = this._oRows[sOption];
      switch(row.type)
      {
         case "check":
            row.control.selected = !row.inverted ? mValue == true : mValue != true;
            break;
         case "volume":
            row.control.value = mValue;
            break;
         case "slider":
            row.control.value = mValue;
            this._mcTabViewer["_lblValue" + sOption].text = !_global.isFinite(mValue) ? this.api.lang.getText("INFINIT") : String(mValue);
            break;
         case "combo":
            if(sOption == "DisplayStyle")
            {
               var isResizable = this.isDisplayResizable();
               mValue = !isResizable ? "normal" : mValue;
               row.control.enabled = isResizable;
               new Color(row.control).setTransform(!isResizable ? {ra:30,rb:149,ga:30,gb:145,ba:30,bb:119} : {ra:100,rb:0,ga:100,gb:0,ba:100,bb:0});
            }
            row.control.selectedIndex = this.getProviderIndex(sOption,mValue);
         default:
      }
   }
   function isDisplayResizable()
   {
      var type = System.capabilities.playerType;
      return type == "PlugIn" || (type == "ActiveX" || type == "StandAlone" && System.capabilities.os.indexOf("Windows") != -1);
   }
   function getProviderIndex(sOption, mValue)
   {
      var provider = this._oProviders[sOption];
      var i = 0;
      while(i < provider.length)
      {
         if(provider[i].value == mValue)
         {
            return i;
         }
         i = i + 1;
      }
      return 0;
   }
   function getOptionName(mcControl)
   {
      for(var option in this._oRows)
      {
         if(this._oRows[option].control == mcControl)
         {
            return option;
         }
      }
      return undefined;
   }
   function closeLists()
   {
      for(var option in this._oRows)
      {
         if(this._oRows[option].type == "combo")
         {
            this._oRows[option].control.removeList();
         }
      }
   }
   function click(oEvent)
   {
      var option = this.getOptionName(oEvent.target);
      if(option != undefined)
      {
         this.api.kernel.OptionsManager.setOption(option,!this._oRows[option].inverted ? oEvent.target.selected : !oEvent.target.selected);
         return undefined;
      }
      switch(oEvent.target._name)
      {
         case "_btnTabGeneral":
         case "_btnTabSound":
         case "_btnTabDisplay":
         case "_btnTabOptimization":
            this.setCurrentTab(oEvent.target._name.substr(7));
            break;
         case "_btnClose":
         case "_btnClose2":
            this.callClose();
            break;
         case "_btnDefault":
            this.api.kernel.OptionsManager.loadDefault();
            break;
         case "_btnShortcuts":
            this.api.ui.loadUIComponent("Shortcuts","Shortcuts",undefined,{bAlwaysOnTop:true});
            break;
         case "_btnClearCache":
            this.api.kernel.askClearCache();
            break;
         case "_btnResetTips":
            this.api.kernel.showMessage(undefined,this.api.lang.getText("DO_U_RESET_TIPS"),"CAUTION_YESNO",{name:"ResetTips",listener:this});
            break;
         case "_btnResetBanner":
            this.api.kernel.showMessage(undefined,this.api.lang.getText("DO_U_RESET_BANNER_LAYOUT"),"CAUTION_YESNO",{name:"ResetBanner",listener:this});
         default:
      }
   }
   function change(oEvent)
   {
      var option = this.getOptionName(oEvent.target);
      var row = this._oRows[option];
      var value = oEvent.target.value;
      if(row.type == "slider")
      {
         value = !(row.infinite && value == oEvent.target.max) ? Math.floor(value) : Number.POSITIVE_INFINITY;
      }
      this.api.kernel.OptionsManager.setOption(option,value);
   }
   function itemSelected(oEvent)
   {
      var option = this.getOptionName(oEvent.target);
      var value = oEvent.target.selectedItem.value;
      if(option == undefined || value == this.api.kernel.OptionsManager.getOption(option))
      {
         return undefined;
      }
      switch(option)
      {
         case "DisplayStyle":
            if(value != "normal")
            {
               this.api.kernel.showMessage(this.api.lang.getText("OPTIONS_DISPLAY"),this.api.lang.getText("DO_U_CHANGE_DISPLAYSTYLE"),"CAUTION_YESNO",{name:"Display",listener:this,params:{value:value}});
               return undefined;
            }
            break;
         case "DefaultQuality":
            this.api.kernel.showMessage(this.api.lang.getText("OPTIONS_DISPLAY"),this.api.lang.getText("DO_U_CHANGE_QUALITY_" + String(value).toUpperCase()),"CAUTION_YESNO",{name:"Quality",listener:this,params:{value:value}});
            return undefined;
         case "AssetsPack":
            this.api.kernel.showMessage(this.api.lang.getText("OPTIONS_DISPLAY"),ASSETS_PACK_RESTART_TEXT,"ERROR_BOX");
         default:
      }
      this.api.kernel.OptionsManager.setOption(option,value);
   }
   function optionChanged(oEvent)
   {
      this.showOption(oEvent.key,oEvent.value);
   }
   function yes(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "AskYesNoDisplay":
            this.api.kernel.OptionsManager.setOption("DisplayStyle",oEvent.target.params.value);
            break;
         case "AskYesNoQuality":
            this.api.kernel.OptionsManager.setOption("DefaultQuality",oEvent.target.params.value);
            break;
         case "AskYesNoResetTips":
            dofus.managers.TipsManager.getInstance().resetDisplayedTipsList();
            break;
         case "AskYesNoResetBanner":
            this.api.kernel.OptionsManager.setOption("BannerLayout","");
         default:
      }
   }
   function no(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "AskYesNoDisplay":
            this.showOption("DisplayStyle",this.api.kernel.OptionsManager.getOption("DisplayStyle"));
            break;
         case "AskYesNoQuality":
            this.showOption("DefaultQuality",this.api.kernel.OptionsManager.getOption("DefaultQuality"));
         default:
      }
   }
   function scroll(oEvent)
   {
      this._mcTabViewer._y = this._mcPlacer._y - this._sbOptions.scrollPosition;
      // Les listes s'ouvrent à une place calculée d'avance : elle change avec le défilement
      this.closeLists();
      for(var option in this._oRows)
      {
         if(this._oRows[option].type == "combo")
         {
            this._oRows[option].control.calculateListSize();
         }
      }
   }
   function onMouseWheel(nDelta, mc)
   {
      if(String(mc._target).indexOf(this._target) != -1 && this._sbOptions._visible)
      {
         this._sbOptions.scrollPosition -= nDelta <= 0 ? - SCROLL_BY : SCROLL_BY;
      }
   }
}
