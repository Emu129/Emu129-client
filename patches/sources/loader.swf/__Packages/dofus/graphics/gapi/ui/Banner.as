class dofus.graphics.gapi.ui.Banner extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _bIsOnFocus;
   var _btnFights;
   var _btnFriends;
   var _btnGiveUp;
   var _btnGuild;
   var _btnHelp;
   var _btnInventory;
   var _btnMap;
   var _btnMount;
   var _btnNextTurn;
   var _btnPvP;
   var _btnMore;
   var _oButtons;
   var _oGauge;
   var _btnQuests;
   var _btnSpells;
   var _btnStatsJob;
   var _cChat;
   var _oWidescreenPanel;
   var _ccChrono;
   var _hHeart;
   var _lastKeyIsShortcut;
   var _lblFinalCountDown;
   var _mcCircleXtraMask;
   var _mcCircleXtraMaskBig;
   var _mcCircleXtraPlacer;
   var _mcRightPanel;
   var _mcRightPanelPlacer;
   var _mcXtra;
   var _mcbMovableBar;
   var _msShortcuts;
   var _oData;
   var _parent;
   var _pvAP;
   var _pvMP;
   var _sCurrentCircleXtra;
   var _txtConsole;
   var addToQueue;
   var api;
   var attachMovie;
   var gapi;
   var getNextHighestDepth;
   var toggleDisplay;
   static var CLASS_NAME = "Banner";
   static var NO_TRANSFORM = {ra:100,rb:0,ga:100,gb:0,ba:100,bb:0};
   static var INACTIVE_TRANSFORM = {ra:50,rb:0,ga:50,gb:0,ba:50,bb:0};
   var _nFightsCount = 0;
   var _bChatAutoFocus = true;
   var _sChatPrefix = "";
   function Banner()
   {
      super();
   }
   function set data(oData)
   {
      this._oData = oData;
   }
   function set fightsCount(nFightsCount)
   {
      this._nFightsCount = nFightsCount;
      this._btnFights._visible = nFightsCount != 0 && (!this.api.datacenter.Game.isFight && this._msShortcuts.currentTab == dofus.graphics.gapi.controls.MouseShortcuts.TAB_ITEMS);
      if(this._btnFights.icon == "")
      {
         this._btnFights.icon = "Eye2";
      }
   }
   function get chatAutoFocus()
   {
      return this._bChatAutoFocus;
   }
   function set chatAutoFocus(bChatAutoFocus)
   {
      this._bChatAutoFocus = bChatAutoFocus;
   }
   // Tchat dessiné par la page web, quand il est affiché (EMU129-306)
   function get webChat()
   {
      return !this._oWidescreenPanel.webChat.isShown ? undefined : this._oWidescreenPanel.webChat;
   }
   // Le tchat est dans le panneau 16/9, en mode sombre
   function get isChatDark()
   {
      return this._oWidescreenPanel.isDark;
   }
   function get chatPrefix()
   {
      return this._sChatPrefix;
   }
   function set txtConsole(sText)
   {
      this._txtConsole.text = sText;
      this.webChat.setText(sText);
   }
   function get chat()
   {
      return this._cChat;
   }
   function get shortcuts()
   {
      return this._msShortcuts;
   }
   function get illustration()
   {
      return this._mcXtra;
   }
   // La mini carte du cercle, et celle qui remplace le chat dans l'affichage 16/9
   function updateMapFlags()
   {
      this._mcXtra.updateFlags();
      this._oWidescreenPanel.map.updateFlags();
   }
   function updateMapHints()
   {
      this._mcXtra.updateHints();
      this._oWidescreenPanel.map.updateHints();
   }
   function updateDisplayStyle()
   {
      this._oWidescreenPanel.update();
   }
   function get illustrationType()
   {
      return this._sCurrentCircleXtra;
   }
   function updateEye()
   {
      this._btnFights._visible = this._nFightsCount != 0 && (!this.api.datacenter.Game.isFight && this._msShortcuts.currentTab == dofus.graphics.gapi.controls.MouseShortcuts.TAB_ITEMS);
      if(this._btnFights.icon == "")
      {
         this._btnFights.icon = "Eye2";
      }
   }
   function setSelectable(bSelectable)
   {
      this._cChat.selectable = bSelectable;
   }
   function insertChat(sText)
   {
      if(this.webChat != undefined)
      {
         this.webChat.insert(sText);
         return undefined;
      }
      this._txtConsole.text += sText;
   }
   function showNextTurnButton(bShow)
   {
      this._btnNextTurn._visible = bShow;
   }
   function showGiveUpButton(bShow)
   {
      this.setXtraFightMask(bShow);
      this._btnGiveUp._visible = bShow;
   }
   function showPoints(bShow)
   {
      this._pvAP._visible = bShow;
      this._pvMP._visible = bShow;
      this._cChat.showSitDown(!bShow);
      if(bShow)
      {
         this._oData.data.addEventListener("lpChanged",this);
         this._oData.data.addEventListener("apChanged",this);
         this._oData.data.addEventListener("mpChanged",this);
         this.apChanged({value:Math.max(0,this._oData.data.AP)});
         this.mpChanged({value:Math.max(0,this._oData.data.MP)});
      }
   }
   function setXtraFightMask(bInFight)
   {
      this.updateGauge();
      this.displayMovableBar(this.api.kernel.OptionsManager.getOption("MovableBar") && (!this.api.kernel.OptionsManager.getOption("HideSpellBar") || this.api.datacenter.Game.isFight));
   }
   function showCircleXtra(sXtraName, bShow, oParams, oComponentParams)
   {
      if(sXtraName == undefined)
      {
         return null;
      }
      if(sXtraName == this._sCurrentCircleXtra && bShow)
      {
         return null;
      }
      if(sXtraName != this._sCurrentCircleXtra && !bShow)
      {
         return null;
      }
      if(this._sCurrentCircleXtra != undefined && bShow)
      {
         this.showCircleXtra(this._sCurrentCircleXtra,false);
      }
      var _loc7_ = new Object();
      var _loc8_ = new Array();
      if(oComponentParams == undefined)
      {
         oComponentParams = new Object();
      }
      this.api.kernel.OptionsManager.setOption("BannerIllustrationMode",sXtraName);
      var _loc6_;
      var _loc9_;
      switch(sXtraName)
      {
         case "artwork":
            _loc6_ = "Loader";
            _loc7_ = {_x:this._mcCircleXtraMask._x,_y:this._mcCircleXtraMask._y,contentPath:dofus.Constants.GUILDS_FACES_PATH + this._oData.data.gfxID + ".swf",enabled:true};
            _loc8_ = ["complete","click"];
            break;
         case "compass":
            _loc9_ = this.api.datacenter.Map;
            _loc6_ = "Compass";
            _loc7_ = {_x:this._mcCircleXtraPlacer._x,_y:this._mcCircleXtraPlacer._y,_width:this._mcCircleXtraPlacer._width,_height:this._mcCircleXtraPlacer._height,arrow:"UI_BannerCompassArrow",noArrow:"UI_BannerCompassNoArrow",background:"UI_BannerCompassBack",targetCoords:this.api.datacenter.Basics.banner_targetCoords,currentCoords:[_loc9_.x,_loc9_.y]};
            _loc8_ = ["click","over","out"];
            break;
         case "clock":
            _loc6_ = "Clock";
            _loc7_ = {_x:this._mcCircleXtraPlacer._x,_y:this._mcCircleXtraPlacer._y,_width:this._mcCircleXtraPlacer._width,_height:this._mcCircleXtraPlacer._height,arrowHours:"UI_BannerClockArrowHours",arrowMinutes:"UI_BannerClockArrowMinutes",background:"UI_BannerClockBack",updateFunction:{object:this.api.kernel.NightManager,method:this.api.kernel.NightManager.getCurrentTime}};
            _loc8_ = ["click","over","out"];
            break;
         case "helper":
            _loc6_ = "Loader";
            _loc7_ = {_x:this._mcCircleXtraPlacer._x,_y:this._mcCircleXtraPlacer._y,contentPath:"Helper",enabled:true};
            _loc8_ = ["click","over","out"];
            break;
         case "map":
            _loc6_ = "MiniMap";
            _loc7_ = {_x:this._mcCircleXtraPlacer._x,_y:this._mcCircleXtraPlacer._y,contentPath:"Map",enabled:true};
            _loc8_ = [];
            break;
         default:
            _loc6_ = "Loader";
            _loc7_ = {_x:this._mcCircleXtraPlacer._x,_y:this._mcCircleXtraPlacer._y,_width:this._mcCircleXtraPlacer._width,_height:this._mcCircleXtraPlacer._height};
      }
      var _loc10_ = null;
      if(bShow)
      {
         for(var k in _loc7_)
         {
            oComponentParams[k] = _loc7_[k];
         }
         _loc10_ = this.attachMovie(_loc6_,"_mcXtra",this.getNextHighestDepth(),oComponentParams);
         this._oGauge.updateIllustration();
         for(var k in _loc8_)
         {
            this._mcXtra.addEventListener(_loc8_[k],this);
         }
         this._mcXtra.swapDepths(this._mcCircleXtraPlacer);
         this._sCurrentCircleXtra = sXtraName;
      }
      else if(this._mcXtra != undefined)
      {
         for(var k in _loc8_)
         {
            this._mcXtra.removeEventListener(_loc8_[k],this);
         }
         this._mcCircleXtraPlacer.swapDepths(this._mcXtra);
         this._mcXtra.removeMovieClip();
         delete this._sCurrentCircleXtra;
      }
      return _loc10_;
   }
   function setCircleXtraParams(oParams)
   {
      for(var k in oParams)
      {
         this._mcXtra[k] = oParams[k];
      }
   }
   function startTimer(nDuration)
   {
      this.setXtraFightMask(true);
      this._ccChrono.startTimer(nDuration);
   }
   function stopTimer()
   {
      this._ccChrono.stopTimer();
   }
   function setChatAutoScroll(bAutoScroll)
   {
      this._cChat.isAutoScrollingEnabled = bAutoScroll;
      this.webChat.updateState();
   }
   function setChatText(sText)
   {
      this._cChat.setText(sText);
   }
   function hideFightModes()
   {
      this._btnTactico._visible = false;
      this._btnCriatura._visible = false;
      this._btnAntiLag._visible = false;
   }
   function resetFightModes()
   {
      this.hideFightModes();
   }
   function showRightPanel(sPanelName, oParams, bUpdate)
   {
      if(this._mcRightPanel.className == sPanelName)
      {
         if(bUpdate)
         {
            this._mcRightPanel.update(oParams.data);
         }
         return undefined;
      }
      if(this._mcRightPanel != undefined)
      {
         this.hideRightPanel();
      }
      oParams._x = this._mcRightPanelPlacer._x;
      oParams._y = this._mcRightPanelPlacer._y;
      var _loc4_ = this.attachMovie(sPanelName,"_mcRightPanel",this.getNextHighestDepth(),oParams);
      _loc4_.swapDepths(this._mcRightPanelPlacer);
      this._oButtons.setCovered(true);
   }
   function hideRightPanel()
   {
      if(this._mcRightPanel != undefined)
      {
         this._mcRightPanel.swapDepths(this._mcRightPanelPlacer);
         this._mcRightPanel.removeMovieClip();
         this._oButtons.setCovered(false);
      }
   }
   function updateSmileysEmotes()
   {
      this._cChat.updateSmileysEmotes();
   }
   function showSmileysEmotesPanel(bShow)
   {
      if(bShow == undefined)
      {
         bShow = true;
      }
      this._cChat.hideSmileys(!bShow);
   }
   function updateLocalPlayer()
   {
      if(this._sCurrentCircleXtra == "artwork")
      {
         this._mcXtra.contentPath = dofus.Constants.GUILDS_FACES_PATH + this._oData.data.gfxID + ".swf";
      }
      this._msShortcuts.meleeVisible = !this._oData.isMutant && this._msShortcuts.currentTab == dofus.graphics.gapi.controls.MouseShortcuts.TAB_SPELLS;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this._btnFights._visible = false;
      this.addToQueue({object:this,method:this.hideEpisodicContent});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
      this.showPoints(false);
      this.showNextTurnButton(false);
      this.showGiveUpButton(false);
      this._mcRightPanelPlacer._visible = false;
      this._mcCircleXtraPlacer._visible = false;
      this.api.ui.unloadUIComponent("FightOptionButtons");
      this.api.kernel.KeyManager.addShortcutsListener("onShortcut",this);
      this.api.kernel.KeyManager.addKeysListener("onKeys",this);
      this.api.kernel.SpeakingItemsManager.triggerEvent(dofus.managers.SpeakingItemsManager.SPEAK_TRIGGER_ON_CONNECT);
      this.api.network.Game.nLastMapIdReceived = -1;
      this._txtConsole.onSetFocus = function()
      {
         this._parent.onSetFocus();
      };
      this._txtConsole.onKillFocus = function()
      {
         this._parent.onKillFocus();
      };
      this._txtConsole.onChanged = function()
      {
         this._parent.api.kernel.KeyManager.onTextTyped();
      };
      this._txtConsole.maxChars = dofus.Constants.MAX_MESSAGE_LENGTH + dofus.Constants.MAX_MESSAGE_LENGTH_MARGIN;
      ank.battlefield.Battlefield.useCacheAsBitmapOnStaticAnim = this.api.lang.getConfigText("USE_CACHEASBITMAP_ON_STATICANIM");
   }
   function linkMovableContainer()
   {
      // Ces cases suivent celles de la barre de raccourcis, qui en gère donc aussi les gestes
      var _loc2_ = this._mcbMovableBar.containers;
      var _loc3_ = 0;
      var _loc4_;
      while(_loc3_ < _loc2_.length)
      {
         _loc4_ = _loc2_[_loc3_];
         this._msShortcuts.setContainer(_loc3_ + 15,_loc4_);
         _loc4_.addEventListener("click",this._msShortcuts);
         _loc4_.addEventListener("dblClick",this._msShortcuts);
         _loc4_.addEventListener("over",this._msShortcuts);
         _loc4_.addEventListener("out",this._msShortcuts);
         _loc4_.addEventListener("drag",this._msShortcuts);
         _loc4_.addEventListener("drop",this._msShortcuts);
         _loc4_.params = {position:_loc3_ + 15};
         _loc3_ = _loc3_ + 1;
      }
   }
   function addListeners()
   {
      this._btnPvP.addEventListener("click",this);
      this._btnMount.addEventListener("click",this);
      this._btnGuild.addEventListener("click",this);
      this._btnStatsJob.addEventListener("click",this);
      this._btnSpells.addEventListener("click",this);
      this._btnInventory.addEventListener("click",this);
      this._btnQuests.addEventListener("click",this);
      this._btnMap.addEventListener("click",this);
      this._btnFriends.addEventListener("click",this);
      this._btnFights.addEventListener("click",this);
      this._btnHelp.addEventListener("click",this);
      this._btnPvP.addEventListener("over",this);
      this._btnMount.addEventListener("over",this);
      this._btnGuild.addEventListener("over",this);
      this._btnStatsJob.addEventListener("over",this);
      this._btnSpells.addEventListener("over",this);
      this._btnInventory.addEventListener("over",this);
      this._btnQuests.addEventListener("over",this);
      this._btnMap.addEventListener("over",this);
      this._btnFriends.addEventListener("over",this);
      this._btnFights.addEventListener("over",this);
      this._btnHelp.addEventListener("over",this);
      this._btnPvP.addEventListener("out",this);
      this._btnMount.addEventListener("out",this);
      this._btnGuild.addEventListener("out",this);
      this._btnStatsJob.addEventListener("out",this);
      this._btnSpells.addEventListener("out",this);
      this._btnInventory.addEventListener("out",this);
      this._btnQuests.addEventListener("out",this);
      this._btnMap.addEventListener("out",this);
      this._btnFriends.addEventListener("out",this);
      this._btnFights.addEventListener("out",this);
      this._btnHelp.addEventListener("out",this);
      this._btnStatsJob.tabIndex = 0;
      this._btnSpells.tabIndex = 1;
      this._btnInventory.tabIndex = 2;
      this._btnQuests.tabIndex = 3;
      this._btnMap.tabIndex = 4;
      this._btnFriends.tabIndex = 5;
      this._btnGuild.tabIndex = 6;
      this._ccChrono.addEventListener("finalCountDown",this);
      this._ccChrono.addEventListener("beforeFinalCountDown",this);
      this._ccChrono.addEventListener("tictac",this);
      this._ccChrono.addEventListener("finish",this);
      this._cChat.addEventListener("filterChanged",this);
      this._cChat.addEventListener("selectSmiley",this);
      this._cChat.addEventListener("selectEmote",this);
      this._cChat.addEventListener("href",this);
      this._oData.addEventListener("lpChanged",this);
      this._oData.addEventListener("lpmaxChanged",this);
      this._btnNextTurn.addEventListener("click",this);
      this._btnNextTurn.addEventListener("over",this);
      this._btnNextTurn.addEventListener("out",this);
      this._btnGiveUp.addEventListener("click",this);
      this._btnGiveUp.addEventListener("over",this);
      this._btnGiveUp.addEventListener("out",this);
      this._oData.SpellsManager.addEventListener("spellLaunched",this);
      this._oData.SpellsManager.addEventListener("nextTurn",this);
      this._pvAP.addEventListener("over",this);
      this._pvAP.addEventListener("out",this);
      this._pvMP.addEventListener("over",this);
      this._pvMP.addEventListener("out",this);
      this._oData.Spells.addEventListener("modelChanged",this);
      this._oData.Inventory.addEventListener("modelChanged",this);
      this._hHeart.onRollOver = function()
      {
         this._parent.over({target:this});
      };
      this._hHeart.onRollOut = function()
      {
         this._parent.out({target:this});
      };
      this._hHeart.onRelease = function()
      {
         this.toggleDisplay();
      };
   }
   function initData()
   {
      this._oGauge = new dofus.graphics.gapi.ui.banner.BannerGauge(this);
      this._oWidescreenPanel = new dofus.graphics.gapi.ui.banner.WidescreenPanel(this);
      switch(this.api.kernel.OptionsManager.getOption("BannerIllustrationMode"))
      {
         case "artwork":
            this.showCircleXtra("artwork",true,{bMask:true});
            break;
         case "clock":
            this.showCircleXtra("clock",true,{bMask:true});
            break;
         case "compass":
            this.showCircleXtra("compass",true);
            break;
         case "helper":
            this.showCircleXtra("helper",true);
            break;
         case "map":
            this.showCircleXtra("map",true,{bMask:true,sMaskSize:"big"});
      }
      this.updateGauge();
      this.drawBar();
      this.lpmaxChanged({value:this._oData.LPmax});
      this.lpChanged({value:this._oData.LP});
      this.api.kernel.ChatManager.refresh();
      if(this.api.kernel.OptionsManager.getOption("MovableBar"))
      {
         this.displayMovableBar(this.api.kernel.OptionsManager.getOption("MovableBar") && (!this.api.kernel.OptionsManager.getOption("HideSpellBar") || this.api.datacenter.Game.isFight));
      }
   }
   // Raccourci ou Maj + clic : directement sur les percepteurs, comme dans Dofus Retro (EMU129-150)
   function openGuild(sTab)
   {
      if(this._oData.guildInfos == undefined)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("UI_ONLY_FOR_GUILD"),"ERROR_CHAT");
      }
      else if(sTab == "TaxCollectors" && !this._oData.guildInfos.isValid)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("NOT_ENOUGHT_MEMBERS_IN_GUILD"),"ERROR_CHAT");
      }
      else
      {
         this.showSmileysEmotesPanel(false);
         this.gapi.loadUIAutoHideComponent("Guild","Guild",{currentTab:sTab});
      }
   }
   function setChatFocus()
   {
      if(this.webChat != undefined)
      {
         this.webChat.focus();
         return undefined;
      }
      Selection.setFocus(this._txtConsole);
   }
   function isChatFocus()
   {
      return this.webChat.isTyping || eval(Selection.getFocus())._name == "_txtConsole";
   }
   function placeCursorAtTheEnd()
   {
      if(this.webChat != undefined)
      {
         this.webChat.focus();
         return undefined;
      }
      Selection.setFocus(this._txtConsole);
      Selection.setSelection(this._txtConsole.text.length,dofus.Constants.MAX_MESSAGE_LENGTH + dofus.Constants.MAX_MESSAGE_LENGTH_MARGIN);
   }
   function setChatFocusWithLastKey(sKey)
   {
      if(!this._bChatAutoFocus)
      {
         return undefined;
      }
      if(Selection.getFocus() != undefined)
      {
         return undefined;
      }
      if(this.webChat != undefined)
      {
         this.webChat.type(sKey);
         return undefined;
      }
      this.setChatFocus();
      this.placeCursorAtTheEnd();
   }
   function setChatPrefix(sPrefix)
   {
      this._sChatPrefix = sPrefix;
      this.webChat.setPrefix(sPrefix);
      if(sPrefix != "")
      {
         this._btnHelp.label = sPrefix;
         this._btnHelp.icon = "";
      }
      else
      {
         this._btnHelp.label = "";
         this._btnHelp.icon = "UI_BannerChatCommandAll";
      }
      this.addToQueue({object:this,method:this.placeCursorAtTheEnd});
   }
   function getChatCommand()
   {
      var _loc2_ = this._txtConsole.text;
      var _loc3_ = _loc2_.split(" ");
      if(_loc3_[0].charAt(0) == "/")
      {
         return _loc2_;
      }
      if(this._sChatPrefix != "")
      {
         return this._sChatPrefix + " " + _loc2_;
      }
      return _loc2_;
   }
   function hideEpisodicContent()
   {
      this._btnPvP._visible = this.api.datacenter.Basics.aks_current_regional_version >= 16;
      this._btnMount._visible = this.api.datacenter.Basics.aks_current_regional_version >= 20;
      this._btnGuild._visible = !this.api.config.isStreaming;
      this._oButtons = new dofus.graphics.gapi.ui.banner.BannerButtons(this);
   }
   function get buttons()
   {
      return this._oButtons;
   }
   // Appelé quand un combat commence ou finit : le chrono, qui s'arrête alors, doit d'abord s'effacer
   function updateGauge()
   {
      this.addToQueue({object:this._oGauge,method:this._oGauge.update});
   }
   function toggleMoreWindow(sWindow, oParams)
   {
      this.api.sounds.events.onBannerRoundButtonClick();
      if(this._oData.isMutant)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("CANT_U_ARE_MUTANT"),"ERROR_CHAT");
         return undefined;
      }
      this.showSmileysEmotesPanel(false);
      this.showMoreButtons(false);
      if(this.gapi.getUIComponent(sWindow) != undefined)
      {
         this.gapi.unloadUIComponent(sWindow);
      }
      else
      {
         this.gapi.loadUIAutoHideComponent(sWindow,sWindow,oParams);
      }
   }
   function showSeasonButtons()
   {
      this._oButtons.showSeasonButtons();
   }
   function showMoreButtons(bShow)
   {
      this._oButtons.showMoreButtons(bShow);
   }
   function showButtonTooltip(sText, btn)
   {
      this.gapi.showTooltip(sText,btn,-3,{bXLimit:true,bYLimit:false,bTopAlign:true});
   }
   function displayChatHelp()
   {
      this.api.kernel.Console.process("/help");
      this._cChat.open(false);
   }
   function displayMovableBar(bShow)
   {
      if(bShow == undefined)
      {
         bShow = this._mcbMovableBar == undefined;
      }
      var _loc3_;
      var _loc4_;
      var _loc5_;
      if(bShow)
      {
         if(this._mcbMovableBar._name != undefined)
         {
            return undefined;
         }
         this._mcbMovableBar = dofus.graphics.gapi.ui.MovableContainerBar(this.api.ui.loadUIComponent("MovableContainerBar","MovableBar",[],{bAlwaysOnTop:true}));
         this._mcbMovableBar.addEventListener("drawBar",this);
         this._mcbMovableBar.addEventListener("drop",this);
         this._mcbMovableBar.addEventListener("dblClick",this);
         _loc3_ = {left:0,top:0,right:this.gapi.screenWidth,bottom:this.gapi.screenHeight};
         _loc4_ = this.api.kernel.OptionsManager.getOption("MovableBarSize");
         _loc5_ = this.api.kernel.OptionsManager.getOption("MovableBarCoord");
         _loc5_ = !_loc5_ ? {x:0,y:(this.gapi.screenHeight - this._mcbMovableBar._height) / 2} : _loc5_;
         this.addToQueue({object:this._mcbMovableBar,method:this._mcbMovableBar.setOptions,params:[9,20,_loc3_,_loc4_,_loc5_]});
      }
      else
      {
         this.api.ui.unloadUIComponent("MovableBar");
      }
   }
   function setMovableBarSize(nSize)
   {
      this._mcbMovableBar.size = nSize;
   }
   function onKeys(sKey)
   {
      if(this._lastKeyIsShortcut)
      {
         this._lastKeyIsShortcut = false;
         return undefined;
      }
      this.setChatFocusWithLastKey(sKey);
   }
   function onShortcut(sShortcut)
   {
      var _loc3_ = true;
      var _loc4_;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      var _loc9_;
      var _loc10_;
      switch(sShortcut)
      {
         case "CTRL_STATE_CHANGED_ON":
            if(this._bIsOnFocus && !(this.api.config.isLinux || this.api.config.isMac))
            {
               fscommand("trapallkeys","false");
            }
            break;
         case "CTRL_STATE_CHANGED_OFF":
            if(this._bIsOnFocus && !(this.api.config.isLinux || this.api.config.isMac))
            {
               fscommand("trapallkeys","true");
            }
            break;
         case "ESCAPE":
            if(this.isChatFocus())
            {
               Selection.setFocus(null);
               _loc3_ = false;
            }
            break;
         case "SEND_CHAT_MSG":
            if(this.isChatFocus())
            {
               if(this._txtConsole.text.length != 0)
               {
                  this.api.kernel.Console.process(this.getChatCommand(),this.api.datacenter.Basics.chatParams);
                  this.api.datacenter.Basics.chatParams = new Object();
                  if(this._txtConsole.text != undefined)
                  {
                     this._txtConsole.text = "";
                  }
                  _loc3_ = false;
               }
            }
            else if(Selection.getFocus() == undefined && this._bChatAutoFocus)
            {
               this.setChatFocus();
            }
            break;
         case "TEAM_MESSAGE":
            if(this.isChatFocus())
            {
               if(this._txtConsole.text.length != 0)
               {
                  _loc4_ = this.getChatCommand();
                  if(_loc4_.charAt(0) == "/")
                  {
                     _loc4_ = _loc4_.substr(_loc4_.indexOf(" ") + 1);
                  }
                  this.api.kernel.Console.process("/t " + _loc4_,this.api.datacenter.Basics.chatParams);
                  this.api.datacenter.Basics.chatParams = new Object();
                  if(this._txtConsole.text != undefined)
                  {
                     this._txtConsole.text = "";
                  }
                  _loc3_ = false;
               }
            }
            else if(Selection.getFocus() == undefined && this._bChatAutoFocus)
            {
               this.setChatFocus();
            }
            break;
         case "GUILD_MESSAGE":
            if(this.isChatFocus())
            {
               if(this._txtConsole.text.length != 0)
               {
                  _loc5_ = this.getChatCommand();
                  if(_loc5_.charAt(0) == "/")
                  {
                     _loc5_ = _loc5_.substr(_loc5_.indexOf(" ") + 1);
                  }
                  this.api.kernel.Console.process("/g " + _loc5_,this.api.datacenter.Basics.chatParams);
                  this.api.datacenter.Basics.chatParams = new Object();
                  if(this._txtConsole.text != undefined)
                  {
                     this._txtConsole.text = "";
                  }
                  _loc3_ = false;
               }
            }
            else if(Selection.getFocus() == undefined && this._bChatAutoFocus)
            {
               this.setChatFocus();
            }
            break;
         case "WHISPER_HISTORY_UP":
            if(this.isChatFocus())
            {
               this._txtConsole.text = this.api.kernel.Console.getWhisperHistoryUp();
               this.addToQueue({object:this,method:this.placeCursorAtTheEnd});
               _loc3_ = false;
            }
            break;
         case "WHISPER_HISTORY_DOWN":
            if(this.isChatFocus())
            {
               this._txtConsole.text = this.api.kernel.Console.getWhisperHistoryDown();
               this.addToQueue({object:this,method:this.placeCursorAtTheEnd});
               _loc3_ = false;
            }
            break;
         case "HISTORY_UP":
            if(this.isChatFocus())
            {
               _loc6_ = this.api.kernel.Console.getHistoryUp();
               if(_loc6_ != undefined)
               {
                  this.api.datacenter.Basics.chatParams = _loc6_.params;
                  this._txtConsole.text = _loc6_.value;
               }
               this.addToQueue({object:this,method:this.placeCursorAtTheEnd});
               _loc3_ = false;
            }
            break;
         case "HISTORY_DOWN":
            if(this.isChatFocus())
            {
               _loc7_ = this.api.kernel.Console.getHistoryDown();
               if(_loc7_ != undefined)
               {
                  this.api.datacenter.Basics.chatParams = _loc7_.params;
                  this._txtConsole.text = _loc7_.value;
               }
               else
               {
                  this._txtConsole.text = "";
               }
               this.addToQueue({object:this,method:this.placeCursorAtTheEnd});
               _loc3_ = false;
            }
            break;
         case "AUTOCOMPLETE":
            // La console complète ses propres commandes
            if(this.gapi.getUIComponent("Debug").isCommandLineFocused)
            {
               break;
            }
            _loc8_ = new Array();
            _loc9_ = this.api.datacenter.Sprites.getItems();
            for(var k in _loc9_)
            {
               if(_loc9_[k] instanceof dofus.datacenter.Character)
               {
                  _loc8_.push(_loc9_[k].name);
               }
            }
            _loc10_ = this.api.kernel.Console.autoCompletion(_loc8_,this._txtConsole.text);
            if(!_loc10_.isFull)
            {
               if(_loc10_.list == undefined || _loc10_.list.length == 0)
               {
                  this.api.sounds.events.onError();
               }
               else
               {
                  this.api.ui.showTooltip(_loc10_.list.sort().join(", "),0,520);
               }
            }
            this._txtConsole.text = _loc10_.result + (!_loc10_.isFull ? "" : " ");
            this.placeCursorAtTheEnd();
            break;
         case "NEXTTURN":
            if(this.api.datacenter.Game.isFight)
            {
               this.api.network.Game.turnEnd();
               _loc3_ = false;
            }
            break;
         case "MAXI":
            this._cChat.open(false);
            _loc3_ = false;
            break;
         case "MINI":
            this._cChat.open(true);
            _loc3_ = false;
            break;
         case "CHARAC":
            if(this.api.kernel.OptionsManager.getOption("BannerShortcuts"))
            {
               this.click({target:this._btnStatsJob});
               _loc3_ = false;
            }
            break;
         case "SPELLS":
            if(this.api.kernel.OptionsManager.getOption("BannerShortcuts"))
            {
               this.click({target:this._btnSpells});
               _loc3_ = false;
            }
            break;
         case "INVENTORY":
            if(this.api.kernel.OptionsManager.getOption("BannerShortcuts"))
            {
               this.click({target:this._btnInventory});
               _loc3_ = false;
            }
            break;
         case "QUESTS":
            if(this.api.kernel.OptionsManager.getOption("BannerShortcuts"))
            {
               this.click({target:this._btnQuests});
               _loc3_ = false;
            }
            break;
         case "MAP":
            if(this.api.kernel.OptionsManager.getOption("BannerShortcuts"))
            {
               this.click({target:this._btnMap});
               _loc3_ = false;
            }
            break;
         case "FRIENDS":
            if(this.api.kernel.OptionsManager.getOption("BannerShortcuts"))
            {
               this.click({target:this._btnFriends});
               _loc3_ = false;
            }
            break;
         case "GUILD":
            if(this.api.kernel.OptionsManager.getOption("BannerShortcuts"))
            {
               this.click({target:this._btnGuild});
               _loc3_ = false;
            }
            break;
         case "MOUNT":
            if(this.api.kernel.OptionsManager.getOption("BannerShortcuts"))
            {
               this.click({target:this._btnMount});
               _loc3_ = false;
            }
            break;
         case "MOUNT_INVENTORY":
            if(this.api.kernel.OptionsManager.getOption("BannerShortcuts") && this._oData.mount != undefined)
            {
               this.api.network.Exchange.request(15);
               _loc3_ = false;
            }
            break;
         case "GUILD_TAX_COLLECTOR":
            if(this.api.kernel.OptionsManager.getOption("BannerShortcuts"))
            {
               this.openGuild("TaxCollectors");
               _loc3_ = false;
            }
            break;
         case "CONQUEST_AND_HUNT":
            if(this.api.kernel.OptionsManager.getOption("BannerShortcuts"))
            {
               this.click({target:this._btnPvP});
               _loc3_ = false;
            }
      }
      this._lastKeyIsShortcut = _loc3_;
      return _loc3_;
   }
   function click(oEvent)
   {
      this.api.kernel.GameManager.signalFightActivity();
      var _loc3_;
      var _loc4_;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      switch(oEvent.target._name)
      {
         case "_btnPvP":
            this.api.sounds.events.onBannerRoundButtonClick();
            if(this.api.datacenter.Player.data.alignment.index == 0)
            {
               this.api.kernel.showMessage(undefined,this.api.lang.getText("NEED_ALIGNMENT"),"ERROR_CHAT");
            }
            else
            {
               this.showSmileysEmotesPanel(false);
               this.gapi.loadUIAutoHideComponent("Conquest","Conquest",{currentTab:"Stats"});
            }
            return;
         case "_btnMount":
            this.api.sounds.events.onBannerRoundButtonClick();
            if(this._oData.isMutant)
            {
               this.api.kernel.showMessage(undefined,this.api.lang.getText("CANT_U_ARE_MUTANT"),"ERROR_CHAT");
               return undefined;
            }
            if(this._oData.mount != undefined)
            {
               this.showSmileysEmotesPanel(false);
               if(this.gapi.getUIComponent("MountAncestorsViewer") != undefined)
               {
                  this.gapi.unloadUIComponent("MountAncestorsViewer");
                  this.gapi.unloadUIComponent("Mount");
               }
               else
               {
                  this.gapi.loadUIAutoHideComponent("Mount","Mount");
               }
            }
            else
            {
               this.api.kernel.showMessage(undefined,this.api.lang.getText("UI_ONLY_FOR_MOUNT"),"ERROR_CHAT");
            }
            return;
         case "_btnGuild":
            this.api.sounds.events.onBannerRoundButtonClick();
            if(this._oData.isMutant)
            {
               this.api.kernel.showMessage(undefined,this.api.lang.getText("CANT_U_ARE_MUTANT"),"ERROR_CHAT");
               return undefined;
            }
            this.openGuild("Members");
            return;
         case "_btnStatsJob":
            this.api.sounds.events.onBannerRoundButtonClick();
            if(this._oData.isMutant)
            {
               this.api.kernel.showMessage(undefined,this.api.lang.getText("CANT_U_ARE_MUTANT"),"ERROR_CHAT");
               return undefined;
            }
            this.showSmileysEmotesPanel(false);
            this.gapi.loadUIAutoHideComponent("StatsJob","StatsJob");
            return;
         case "_btnSpells":
            this.api.sounds.events.onBannerRoundButtonClick();
            if(this._oData.isMutant)
            {
               this.api.kernel.showMessage(undefined,this.api.lang.getText("CANT_U_ARE_MUTANT"),"ERROR_CHAT");
               return undefined;
            }
            this.showSmileysEmotesPanel(false);
            this.gapi.loadUIAutoHideComponent("Spells","Spells");
            return;
         case "_btnInventory":
            this.api.sounds.events.onBannerRoundButtonClick();
            this.showSmileysEmotesPanel(false);
            this.gapi.loadUIAutoHideComponent("Inventory","Inventory");
            return;
         case "_btnQuests":
            this.api.sounds.events.onBannerRoundButtonClick();
            this.showSmileysEmotesPanel(false);
            this.gapi.loadUIAutoHideComponent("Quests","Quests");
            return;
         case "_btnMap":
            this.api.sounds.events.onBannerRoundButtonClick();
            this.showSmileysEmotesPanel(false);
            this.gapi.loadUIAutoHideComponent("MapExplorer","MapExplorer");
            return;
         case "_btnFriends":
            this.api.sounds.events.onBannerRoundButtonClick();
            this.showSmileysEmotesPanel(false);
            this.gapi.loadUIAutoHideComponent("Friends","Friends");
            return;
         case "_btnFights":
            if(!this.api.datacenter.Game.isFight)
            {
               this.gapi.loadUIComponent("FightsInfos","FightsInfos");
            }
            return;
         case "_btnHelp":
            this.showPrefixMenu();
            return;
         case "_btnNextTurn":
            if(this.api.datacenter.Game.isFight)
            {
               this.api.network.Game.turnEnd();
            }
            return;
         case "_btnGiveUp":
            if(this.api.datacenter.Game.isFight)
            {
               if(this.api.datacenter.Game.isSpectator)
               {
                  this.api.network.Game.leave();
               }
               else
               {
                  this.api.kernel.GameManager.giveUpGame();
               }
            }
            return;
         case "_mcXtra":
            if(!Key.isDown(Key.SHIFT))
            {
               if(this._sCurrentCircleXtra == "helper" && dofus.managers.TipsManager.getInstance().hasNewTips())
               {
                  dofus.managers.TipsManager.getInstance().displayNextTips();
                  return;
               }
               _loc5_ = this.api.ui.createPopupMenu();
               if(this._sCurrentCircleXtra == "helper")
               {
                  _loc5_.addStaticItem(this.api.lang.getText("HELP_ME"));
                  _loc5_.addItem(this.api.lang.getText("KB_TITLE"),this.api.ui,this.api.ui.loadUIComponent,["KnownledgeBase","KnownledgeBase"],true);
                  _loc5_.addStaticItem(this.api.lang.getText("OTHER_DISPLAY_OPTIONS"));
               }
               _loc5_.addItem(this.api.lang.getText("BANNER_ARTWORK"),this,this.showCircleXtra,["artwork",true,{bMask:true}],this._sCurrentCircleXtra != "artwork");
               _loc5_.addItem(this.api.lang.getText("BANNER_CLOCK"),this,this.showCircleXtra,["clock",true,{bMask:true}],this._sCurrentCircleXtra != "clock");
               _loc5_.addItem(this.api.lang.getText("BANNER_COMPASS"),this,this.showCircleXtra,["compass",true],this._sCurrentCircleXtra != "compass");
               _loc5_.addItem(this.api.lang.getText("BANNER_HELPER"),this,this.showCircleXtra,["helper",true],this._sCurrentCircleXtra != "helper");
               _loc5_.addItem(this.api.lang.getText("BANNER_MAP"),this,this.showCircleXtra,["map",true,{bMask:true,sMaskSize:"big"}],this._sCurrentCircleXtra != "map");
               _loc5_.show(_root._xmouse,_root._ymouse,true);
            }
            else
            {
               this.api.kernel.GameManager.showPlayerPopupMenu(undefined,this.api.datacenter.Player.Name);
            }
            return;
         default:
            switch(this._msShortcuts.currentTab)
            {
               case "Spells":
                  this.api.sounds.events.onBannerSpellSelect();
                  if(this.api.kernel.TutorialManager.isTutorialMode)
                  {
                     this.api.kernel.TutorialManager.onWaitingCase({code:"SPELL_CONTAINER_SELECT",params:[Number(oEvent.target._name.substr(4))]});
                     break;
                  }
                  if(this.gapi.getUIComponent("Spells") != undefined)
                  {
                     return undefined;
                  }
                  _loc6_ = oEvent.target.contentData;
                  if(_loc6_ == undefined)
                  {
                     return undefined;
                  }
                  this.api.kernel.GameManager.switchToSpellLaunch(_loc6_,true);
                  break;
               case "Items":
                  if(this.api.kernel.TutorialManager.isTutorialMode)
                  {
                     this.api.kernel.TutorialManager.onWaitingCase({code:"OBJECT_CONTAINER_SELECT",params:[Number(oEvent.target._name.substr(4))]});
                     break;
                  }
                  if(Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY) && (oEvent.target.contentData != undefined && !oEvent.target.notInChat))
                  {
                     this.api.kernel.GameManager.insertItemInChat(oEvent.target.contentData);
                     return undefined;
                  }
                  oEvent.target.notInChat = false;
                  _loc7_ = this.gapi.getUIComponent("Inventory");
                  if(_loc7_ != undefined)
                  {
                     _loc7_.showItemInfos(oEvent.target.contentData);
                  }
                  else
                  {
                     _loc8_ = oEvent.target.contentData;
                     if(_loc8_ == undefined)
                     {
                        return undefined;
                     }
                     if(this.api.datacenter.Player.canUseObject)
                     {
                        if(_loc8_.canTarget)
                        {
                           this.api.kernel.GameManager.switchToItemTarget(_loc8_);
                        }
                        else if(_loc8_.canUse && oEvent.keyBoard)
                        {
                           this.api.network.Items.use(_loc8_.ID);
                        }
                     }
                  }
            }
            return;
      }
   }
   function dblClick(oEvent)
   {
      if(oEvent.target == this._mcbMovableBar)
      {
         this._mcbMovableBar.size = this._mcbMovableBar.size != 0 ? 0 : this.api.kernel.OptionsManager.getOption("MovableBarSize");
         return undefined;
      }
   }
   function beforeFinalCountDown(oEvent)
   {
      this.api.kernel.TipsManager.showNewTip(dofus.managers.TipsManager.TIP_FINAL_COUNTDOWN);
   }
   function finalCountDown(oEvent)
   {
      this._mcXtra._visible = false;
      this._lblFinalCountDown.text = oEvent.value;
   }
   function tictac(oEvent)
   {
      this.api.sounds.events.onBannerTimer();
   }
   function finish(oEvent)
   {
      this._mcXtra._visible = true;
      if(this._lblFinalCountDown.text != undefined)
      {
         this._lblFinalCountDown.text = "";
      }
   }
   function complete(oEvent)
   {
      var _loc3_ = this.api.kernel.OptionsManager.getOption("BannerIllustrationMode");
      if(oEvent.target.contentPath.indexOf("artworks") != -1 && _loc3_ == "helper")
      {
         this.showCircleXtra("helper",true);
      }
      else
      {
         this.api.colors.addSprite(this._mcXtra.content,this._oData.data);
      }
   }
   // core.swf remplace click et over : les siennes sont gardées, sauf pour les boutons traités ici. DofusCore l'appelle
   // après son chargement.
   static function installHandlers()
   {
      var oPrototype = dofus.graphics.gapi.ui.Banner.prototype;
      oPrototype.coreClick = oPrototype.click;
      oPrototype.click = oPrototype.emuClick;
      oPrototype.coreOver = oPrototype.over;
      oPrototype.over = oPrototype.emuOver;
      // Cercle d'expérience de core.swf : la jauge au choix le remplace
      oPrototype.activarCirculoXP = oPrototype.updateGauge;
      // Modes tactique et créature : dans les boutons de combat, comme dans le Retro (EMU129-137). L'allègement des
      // combats de core.swf laisse la place aux optimisations des options (EMU129-136).
      oPrototype.updateMessage = oPrototype.hideFightModes;
      oPrototype.refrescarModos = oPrototype.resetFightModes;
   }
   // Les canaux où écrire, avec celui des VIP que core.swf ne connaît pas (EMU129-345)
   function showPrefixMenu()
   {
      var aFilters = this.api.lang.getConfigText("CHAT_FILTERS");
      var oMenu = this.api.ui.createPopupMenu();
      oMenu.addStaticItem(this.api.lang.getText("CHAT_PREFIX"));
      oMenu.addItem(this.api.lang.getText("DEFAUT"),this,this.setChatPrefix,[""]);
      oMenu.addItem(this.api.lang.getText("TEAM") + " (/t)",this,this.setChatPrefix,["/t"],this.api.datacenter.Game.isFight);
      oMenu.addItem(this.api.lang.getText("PARTY") + " (/p)",this,this.setChatPrefix,["/p"],this.api.ui.getUIComponent("Party") != undefined);
      oMenu.addItem(this.api.lang.getText("GUILD") + " (/g)",this,this.setChatPrefix,["/g"],this.api.datacenter.Player.guildInfos != undefined);
      if(aFilters[4])
      {
         oMenu.addItem(this.api.lang.getText("ALIGNMENT") + " (/a)",this,this.setChatPrefix,["/a"],this.api.datacenter.Player.alignment.index != 0);
      }
      if(aFilters[5])
      {
         oMenu.addItem(this.api.lang.getText("RECRUITMENT") + " (/r)",this,this.setChatPrefix,["/r"]);
      }
      if(aFilters[6])
      {
         oMenu.addItem(this.api.lang.getText("TRADE") + " (/b)",this,this.setChatPrefix,["/b"]);
      }
      if(aFilters[7])
      {
         oMenu.addItem(this.api.lang.getText("MEETIC") + " (/i)",this,this.setChatPrefix,["/i"]);
      }
      if(this.api.datacenter.Player.isVip)
      {
         oMenu.addItem(this.api.lang.getText("VIP_CHANNEL") + " (/v)",this,this.setChatPrefix,["/v"]);
      }
      if(this.api.datacenter.Player.isAuthorized)
      {
         oMenu.addItem(this.api.lang.getText("PRIVATE_CHANNEL") + " (/q)",this,this.setChatPrefix,["/q"]);
      }
      oMenu.addItem(this.api.lang.getText("HELP"),this,this.displayChatHelp,[]);
      oMenu.show(this._btnHelp._x,this._btnHelp._y,true);
   }
   function emuClick(oEvent)
   {
      if(oEvent.target == this._btnHelp)
      {
         this.showPrefixMenu();
         return undefined;
      }
      if(oEvent.target == this._mcXtra && !Key.isDown(Key.SHIFT) && !(this._sCurrentCircleXtra == "helper" && dofus.managers.TipsManager.getInstance().hasNewTips()))
      {
         if(!this.isCircleCovered())
         {
            this.showCircleMenu();
         }
         return undefined;
      }
      if(this._oButtons.getPosition(oEvent.target._name) != undefined)
      {
         this.showMoreButtons(false);
      }
      if(oEvent.target._name == "_btnGuild" && Key.isDown(Key.SHIFT) && !this._oData.isMutant)
      {
         this.api.sounds.events.onBannerRoundButtonClick();
         this.openGuild("TaxCollectors");
         return undefined;
      }
      // En saison Parchomancie, le grimoire remplace la fenêtre des sorts (EMU129-379)
      if(oEvent.target._name == "_btnSpells" && this._oData.SpellDecks.isOpen && !this._oData.isMutant)
      {
         this.api.sounds.events.onBannerRoundButtonClick();
         this.showSmileysEmotesPanel(false);
         this.gapi.loadUIAutoHideComponent("SpellsCollection","SpellsCollection");
         return undefined;
      }
      if(oEvent.target._name != "_btnStatsJob" || this._oData.isMutant)
      {
         this.coreClick(oEvent);
         return undefined;
      }
      this.api.sounds.events.onBannerRoundButtonClick();
      this.showSmileysEmotesPanel(false);
      this.gapi.loadUIAutoHideComponent("Characteristics","Characteristics");
   }
   // Clic droit sur le cercle : au centre, le menu de l'illustration ; autour, celui de la jauge (EMU129-263)
   function onRightClick()
   {
      if(this._oGauge.isIllustrationUnderMouse() && !this.isIllustrationCovered())
      {
         this.showCircleMenu();
         return true;
      }
      if(this.api.datacenter.Game.isFight || !this._oGauge.isUnderMouse())
      {
         return false;
      }
      this._oGauge.showMenu();
      return true;
   }
   // La mini-carte entend aussi les clics donnés sur ce qui la recouvre
   function isCircleCovered()
   {
      return ank.gapi.controls.PopupMenu.hasCaughtClick() || this.isIllustrationCovered();
   }
   function isIllustrationCovered()
   {
      var nX = _root._xmouse;
      var nY = _root._ymouse;
      return this._btnGiveUp._visible && this._btnGiveUp.hitTest(nX,nY,true) || this._hHeart.hitTest(nX,nY,true);
   }
   function showCircleMenu()
   {
      var oLang = this.api.lang;
      var oMenu = this.api.ui.createPopupMenu();
      oMenu.addItem(oLang.getText("SHOW") + " >>",this._oGauge,this._oGauge.showMenu);
      if(this._sCurrentCircleXtra == "helper")
      {
         oMenu.addStaticItem(oLang.getText("HELP_ME"));
         oMenu.addItem(oLang.getText("KB_TITLE"),this.api.ui,this.api.ui.loadUIComponent,["KnownledgeBase","KnownledgeBase"],true);
         oMenu.addStaticItem(oLang.getText("OTHER_DISPLAY_OPTIONS"));
      }
      var aIllustrations = ["artwork","clock","compass","helper","map"];
      var i = 0;
      while(i < aIllustrations.length)
      {
         oMenu.addItem(oLang.getText("BANNER_" + aIllustrations[i].toUpperCase()),this,this.showCircleXtra,[aIllustrations[i],true],this._sCurrentCircleXtra != aIllustrations[i]);
         i = i + 1;
      }
      oMenu.show(_root._xmouse,_root._ymouse,true);
   }
   function emuOver(oEvent)
   {
      var sText;
      switch(oEvent.target._name)
      {
         case "_btnStatsJob":
            sText = this.getCharacteristicsTooltip();
            break;
         case "_btnInventory":
            sText = this.api.lang.getText("YOUR_INVENTORY") + "\n\n" + this.api.lang.getText("PLAYER_WEIGHT",[this.formatNumber(this._oData.currentWeight),this.formatNumber(this._oData.maxWeight)]);
            break;
         case "_btnPvP":
            sText = this._oButtons.getPvPTooltip();
            break;
         default:
            this.coreOver(oEvent);
            return undefined;
      }
      this.showButtonTooltip(sText,oEvent.target);
   }
   // Comme dans Dofus Retro : avancée dans le niveau et expérience qui manque
   function getCharacteristicsTooltip()
   {
      var sText = this.api.lang.getText("YOUR_STATS_JOB");
      if(this._oData.Level < 200)
      {
         sText += "\n\n" + this.api.lang.getText("NEXT_LEVEL") + " " + this._oData.xpPercent + "%\n" + this.api.lang.getText("REQUIRED") + " " + this.formatNumber(this._oData.XPhigh - this._oData.XP) + " " + this.api.lang.getText("WORD_XP");
      }
      return sText;
   }
   function formatNumber(nValue)
   {
      return new ank.utils.ExtendedString(nValue).addMiddleChar(this.api.lang.getConfigText("THOUSAND_SEPARATOR"),3);
   }
   function over(oEvent)
   {
      if(!this.gapi.isCursorHidden())
      {
         return undefined;
      }
      var _loc3_;
      var _loc4_;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      switch(oEvent.target._name)
      {
         case "_btnHelp":
            this.gapi.showTooltip(this.api.lang.getText("CHAT_MENU"),oEvent.target,-20,{bXLimit:false,bYLimit:false});
            return;
         case "_btnGiveUp":
            if(this.api.datacenter.Game.isSpectator)
            {
               _loc3_ = this.api.lang.getText("GIVE_UP_SPECTATOR");
            }
            else if(this.api.datacenter.Game.fightType == dofus.managers.GameManager.FIGHT_TYPE_CHALLENGE || !this.api.datacenter.Basics.aks_current_server.isHardcore())
            {
               _loc3_ = this.api.lang.getText("GIVE_UP");
            }
            else
            {
               _loc3_ = this.api.lang.getText("SUICIDE");
            }
            this.gapi.showTooltip(_loc3_,oEvent.target,-20,{bXLimit:true,bYLimit:false});
            return;
         case "_btnPvP":
            this.gapi.showTooltip(this.api.lang.getText("CONQUEST_WORD"),oEvent.target,-20,{bXLimit:true,bYLimit:false});
            return;
         case "_btnMount":
            this.gapi.showTooltip(this.api.lang.getText("MY_MOUNT"),oEvent.target,-20,{bXLimit:true,bYLimit:false});
            return;
         case "_btnGuild":
            this.gapi.showTooltip(this.api.lang.getText("YOUR_GUILD"),oEvent.target,-20,{bXLimit:true,bYLimit:false});
            return;
         case "_btnStatsJob":
            this.gapi.showTooltip(this.api.lang.getText("YOUR_STATS_JOB"),oEvent.target,-20,{bXLimit:true,bYLimit:false});
            return;
         case "_btnSpells":
            this.gapi.showTooltip(this.api.lang.getText("YOUR_SPELLS"),oEvent.target,-20,{bXLimit:true,bYLimit:false});
            return;
         case "_btnQuests":
            this.gapi.showTooltip(this.api.lang.getText("YOUR_QUESTS"),oEvent.target,-20,{bXLimit:true,bYLimit:false});
            return;
         case "_btnInventory":
            this.gapi.showTooltip(this.api.lang.getText("YOUR_INVENTORY"),oEvent.target,-20,{bXLimit:true,bYLimit:false});
            return;
         case "_btnMap":
            this.gapi.showTooltip(this.api.lang.getText("YOUR_BOOK"),oEvent.target,-20,{bXLimit:true,bYLimit:false});
            return;
         case "_btnFriends":
            this.gapi.showTooltip(this.api.lang.getText("YOUR_FRIENDS"),oEvent.target,-20,{bXLimit:true,bYLimit:false});
            return;
         case "_btnFights":
            if(this._nFightsCount != 0)
            {
               this.gapi.showTooltip(ank.utils.PatternDecoder.combine(this.api.lang.getText("FIGHTS_ON_MAP",[this._nFightsCount]),"m",this._nFightsCount < 2),oEvent.target,-20,{bYLimit:false});
            }
            return;
         case "_btnNextTurn":
            this.gapi.showTooltip(this.api.lang.getText("NEXT_TURN"),oEvent.target,-20,{bXLimit:true,bYLimit:false});
            return;
         case "_pvAP":
            this.gapi.showTooltip(this.api.lang.getText("ACTIONPOINTS"),oEvent.target,-20,{bXLimit:true,bYLimit:false});
            return;
         case "_pvMP":
            this.gapi.showTooltip(this.api.lang.getText("MOVEPOINTS"),oEvent.target,-20,{bXLimit:true,bYLimit:false});
            return;
         case "_mcXtra":
            switch(this._sCurrentCircleXtra)
            {
               case "compass":
                  _loc4_ = oEvent.target.targetCoords;
                  if(_loc4_ == undefined)
                  {
                     this.gapi.showTooltip(this.api.lang.getText("BANNER_SET_FLAG"),oEvent.target,0,{bXLimit:true,bYLimit:false});
                  }
                  else
                  {
                     this.gapi.showTooltip(_loc4_[0] + ", " + _loc4_[1],oEvent.target,0,{bXLimit:true,bYLimit:false});
                  }
                  break;
               case "clock":
                  this.gapi.showTooltip(this.api.kernel.NightManager.time + "\n" + this.api.kernel.NightManager.getCurrentDateString(),oEvent.target,0,{bXLimit:true,bYLimit:false});
                  break;
               case "map":
                  this.gapi.showTooltip(oEvent.target.tooltip,oEvent.target,0,{bXLimit:true,bYLimit:false});
            }
            return;
         case "_hHeart":
            this.gapi.showTooltip(this.api.lang.getText("HELP_LIFE"),oEvent.target,-20);
            return;
         default:
            switch(this._msShortcuts.currentTab)
            {
               case "Spells":
                  _loc5_ = oEvent.target.contentData;
                  if(_loc5_ != undefined)
                  {
                     this.gapi.showTooltip(_loc5_.name + " (" + _loc5_.apCost + " " + this.api.lang.getText("AP") + (_loc5_.actualCriticalHit <= 0 ? "" : ", " + this.api.lang.getText("ACTUAL_CRITICAL_CHANCE") + ": 1/" + _loc5_.actualCriticalHit) + ")",oEvent.target,-20,{bXLimit:true,bYLimit:false});
                  }
                  break;
               case "Items":
                  _loc6_ = oEvent.target.contentData;
                  if(_loc6_ != undefined)
                  {
                     _loc7_ = _loc6_.name;
                     if(this.gapi.getUIComponent("Inventory") == undefined)
                     {
                        if(_loc6_.canUse && _loc6_.canTarget)
                        {
                           _loc7_ += "\n" + this.api.lang.getText("HELP_SHORTCUT_DBLCLICK_CLICK");
                        }
                        else
                        {
                           if(_loc6_.canUse)
                           {
                              _loc7_ += "\n" + this.api.lang.getText("HELP_SHORTCUT_DBLCLICK");
                           }
                           if(_loc6_.canTarget)
                           {
                              _loc7_ += "\n" + this.api.lang.getText("HELP_SHORTCUT_CLICK");
                           }
                        }
                     }
                     this.gapi.showTooltip(_loc7_,oEvent.target,-30,{bXLimit:true,bYLimit:false});
                  }
            }
            return;
      }
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
   function drop(oEvent)
   {
      if(oEvent.target == this._mcbMovableBar)
      {
         this.api.kernel.OptionsManager.setOption("MovableBarCoord",{x:this._mcbMovableBar._x,y:this._mcbMovableBar._y});
      }
   }
   function filterChanged(oEvent)
   {
      this.api.network.Chat.subscribeChannels(oEvent.filter,oEvent.selected);
   }
   function lpChanged(oEvent)
   {
      this._hHeart.value = oEvent.value;
   }
   function lpmaxChanged(oEvent)
   {
      this._hHeart.max = oEvent.value;
   }
   function apChanged(oEvent)
   {
      this._pvAP.value = oEvent.value;
      if(!this.api.datacenter.Game.isFight)
      {
      }
      this._msShortcuts.setSpellStateOnAllContainers();
   }
   function mpChanged(oEvent)
   {
      this._pvMP.value = Math.max(0,oEvent.value);
   }
   function selectSmiley(oEvent)
   {
      this.api.network.Chat.useSmiley(oEvent.index);
   }
   function selectEmote(oEvent)
   {
      this.api.network.Emotes.useEmote(oEvent.index);
   }
   function spellLaunched(oEvent)
   {
      this._msShortcuts.setSpellStateOnContainer(oEvent.spell.position);
   }
   function nextTurn(oEvent)
   {
      this._msShortcuts.setSpellStateOnAllContainers();
   }
   function href(oEvent)
   {
      var _loc3_ = oEvent.params.split(",");
      var _loc4_;
      switch(_loc3_[0])
      {
         case "HunterAcceptPvPHunt":
            this.api.network.Game.acceptHunt();
            break;
         case "OpenGuildTaxCollectors":
            this.addToQueue({object:this.gapi,method:this.gapi.loadUIAutoHideComponent,params:["Guild","Guild",{currentTab:"TaxCollectors"},{bStayIfPresent:true}]});
            break;
         case "OpenPayZoneDetails":
            this.addToQueue({object:this.gapi,method:this.gapi.loadUIComponent,params:["PayZoneDialog2","PayZoneDialog2",{name:"El Pemy",gfx:"9059",dialogID:dofus.graphics.gapi.ui.PayZoneDialog.PAYZONE_DETAILS},{bForceLoad:true}]});
            break;
         case "showFightResults":
            this.api.kernel.GameManager.showFightResultsById(Number(_loc3_[1]));
            break;
         case "ShowPlayerPopupMenu":
            if(_loc3_[2] != undefined && (String(_loc3_[2]).length > 0 && _loc3_[2] != ""))
            {
               this.addToQueue({object:this.api.kernel.GameManager,method:this.api.kernel.GameManager.showPlayerPopupMenu,params:[undefined,_loc3_[1],null,null,null,_loc3_[2],this.api.datacenter.Player.isAuthorized]});
            }
            else
            {
               this.addToQueue({object:this.api.kernel.GameManager,method:this.api.kernel.GameManager.showPlayerPopupMenu,params:[undefined,_loc3_[1]]});
            }
            break;
         case "ShowMessagePopupMenu":
            this.addToQueue({object:this.api.kernel.GameManager,method:this.api.kernel.GameManager.showMessagePopupMenu,params:[_loc3_[1],_loc3_[2],_global.unescape(_loc3_[3])]});
            break;
         case "highlightSprite":
            this.api.kernel.GameManager.highlightFighters(_loc3_.slice(1));
            break;
         case "ShowItemViewer":
            _loc4_ = this.api.kernel.ChatManager.getItemFromBuffer(Number(_loc3_[1]));
            if(_loc4_ == undefined)
            {
               this.addToQueue({object:this.api.kernel,method:this.api.kernel.showMessage,params:[this.api.lang.getText("ERROR_WORD"),this.api.lang.getText("ERROR_ITEM_CANT_BE_DISPLAYED"),"ERROR_BOX"]});
            }
            else
            {
               this.addToQueue({object:dofus.graphics.gapi.ui.EncyclopediaDetailsWindow,method:dofus.graphics.gapi.ui.EncyclopediaDetailsWindow.openForItem,params:[_loc4_]});
            }
            break;
         case "viewAchievement":
            this.addToQueue({object:dofus.graphics.gapi.ui.Achievements,method:dofus.graphics.gapi.ui.Achievements.open,params:[Number(_loc3_[1])]});
            break;
         case "viewBestiary":
            this.addToQueue({object:dofus.graphics.gapi.ui.EncyclopediaDetailsWindow,method:dofus.graphics.gapi.ui.EncyclopediaDetailsWindow.openForMonster,params:[Number(_loc3_[1])]});
            break;
         case "updateCompass":
            this.api.kernel.GameManager.updateCompass(Number(_loc3_[1]),Number(_loc3_[2]));
            break;
         case "ShowLinkWarning":
            this.addToQueue({object:this.api.ui,method:this.api.ui.loadUIComponent,params:["AskLinkWarning","AskLinkWarning",{text:this.api.lang.getText(_loc3_[1])}]});
         default:
            return;
      }
   }
   function drawBar(oEvent)
   {
      this.linkMovableContainer();
      this._msShortcuts.updateCurrentTabInformations();
      if(this._msShortcuts.currentTab == dofus.graphics.gapi.controls.MouseShortcuts.TAB_SPELLS)
      {
         this._btnFights._visible = false;
      }
      else
      {
         this._btnFights._visible = this._nFightsCount != 0 && !this.api.datacenter.Game.isFight;
      }
   }
   function onSetFocus()
   {
      if(this.api.config.isLinux || this.api.config.isMac)
      {
         fscommand("trapallkeys","false");
      }
      else
      {
         this._bIsOnFocus = true;
      }
   }
   function onKillFocus()
   {
      if(this.api.config.isLinux || this.api.config.isMac)
      {
         fscommand("trapallkeys","true");
      }
      else
      {
         this._bIsOnFocus = false;
      }
   }
}
