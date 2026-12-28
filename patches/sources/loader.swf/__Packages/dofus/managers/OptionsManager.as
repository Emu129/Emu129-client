class dofus.managers.OptionsManager extends dofus.utils.ApiElement
{
   var _so;
   var _bWindowInactive;
   var api;
   var dispatchEvent;
   static var DEFAULT_VALUES = {loaded:true,Grid:false,Transparency:false,SpriteInfos:true,SpriteMove:true,MapInfos:true,AutoHideSmileys:false,StringCourse:true,PointsOverHead:true,ChatEffects:true,CreaturesMode:50,Buff:true,GuildMessageSound:false,BannerShortcuts:true,BannerGaugeMode:"xp",BannerLayout:"",BannerLayoutLocked:false,StartTurnSound:true,TipsOnStart:true,DisplayStyle:"normal",WidescreenPanelOnRight:true,LimitWidescreenPanelWidth:true,DarkChat:true,DebugSizeIndex:0,ServerPortIndex:0,MovableBar:false,ViewAllMonsterInGroup:true,MovableBarSize:5,ShortcutSet:1,ShortcutSetDefault:1,CharacterPreview:true,MapFilters:[0,1,1,1,1,1,1],Aura:true,AudioMusicVol:60,AudioEffectVol:100,AudioEnvVol:60,AudioMusicMute:false,AudioEffectMute:false,AudioEnvMute:false,FloatingTipsCoord:new com.ankamagames.types.Point(415,30),DisplayingFreshTips:true,CensorshipFilter:true,BigStoreSellFilter:false,DisplayBigStoreAsGrid:false,RememberAccountName:false,LastAccountNameUsed:"",DefaultQuality:"high",ConquestFilter:-2,FightGroupAutoLock:false,BannerIllustrationMode:"artwork",AskForWrongCraft:true,AdvancedLineOfSight:true,RemindTurnTime:true,HideSpellBar:false,SeeAllSpell:true,UseSpeakingItems:true,ConfirmDropItem:true,TimestampInChat:true,ViewDicesDammages:false,SeeDamagesColor:true,UseLightEndFightUI:false,RegroupDamage:true,ViewHPAsBar:true,ShowFixRes:false,RightClickToCast:true,StylePoint:true,TargetCellOnly:false,ColorfulTactic:true,GlowOnCurrentPlayer:true,AnimateHPBar:true,HideInventoryItemsCornerIcon:false,HideSpritesUIFullscreen:true,EnableAntiLag:true,AntiLagForeground:false,AntiLagHideSpellAnimation:true,AntiLagHideHit:true,AntiLagHideCriticalHit:true,AntiLagHideDie:false,AntiLagHideStringCourse:true,AntiLagHidePoints:true,AntiLagHideTimeline:false,AntiLagHideSpritesFight:false,AntiLagHideEmotes:true,AntiLagOptimizeMovement:true,AntiLagHideSpritesExceptPartyMembers:false,AntiLagHideMerchants:false,AntiLagHideChildMonsters:false,NightMode:true,RemasteredSpellIconsPack:"remastered",AssetsPack:"remastered",AchievementSound:true,DisplayAchievementButton:true};
   // Valeurs par défaut de notre client avant l'EMU129-150
   static var FORMER_DEFAULTS = {SpriteMove:false,MapInfos:false,BannerShortcuts:false,MapFilters:[0,1,0,1],AdvancedLineOfSight:false,TimestampInChat:false};
   // Masquages d'EMU129-61, appliqués tout le temps, et les options du Retro qui les remplacent (EMU129-136)
   static var FORMER_HIDING_OPTIONS = {HideSpellAnimation:"AntiLagHideSpellAnimation",HideHitAnimation:"AntiLagHideHit",HideCriticalHitAnimation:"AntiLagHideCriticalHit",HideDeathAnimation:"AntiLagHideDie",HideFighters:"AntiLagHideSpritesFight",HideMerchants:"AntiLagHideMerchants"};
   static var _sSelf = null;
   // Styles d'icônes de sorts du client Dofus Retro (option « Icônes de sorts ») : un dossier par style
   static var SPELL_ICONS_PACKS = ["remastered","contrast","classic"];
   static function applyAssetsPack()
   {
      // « Classique » : décors, musiques, bruitages et animations du client 1.29, gardés dans des dossiers classic/ (EMU129-83, EMU129-55).
      // Lu directement dans les options enregistrées : le son et les décors sont chargés avant OptionsManager.
      var _loc2_ = _global[dofus.Constants.GLOBAL_SO_OPTIONS_NAME].data.AssetsPack;
      if(_loc2_ == "classic")
      {
         dofus.Constants.GROUND_FILE = dofus.Constants.CLIPS_PATH + "classic/ground.swf";
         dofus.Constants.OBJECTS_FILE = dofus.Constants.CLIPS_PATH + "classic/objects.swf";
         dofus.Constants.SOUND_EFFECTS_PACKAGE = dofus.Constants.AUDIO_PATH + "classic/effects.swf";
         dofus.Constants.SOUND_MUSICS_PACKAGE = dofus.Constants.AUDIO_PATH + "classic/musics.swf";
      }
      else if(!_global.EMU_FRAMERATE_60)
      {
         // Remastered sans 60 images/s (client de bureau, EMU129-85) : décors HD dont les décors animés restent en 1.29
         dofus.Constants.OBJECTS_FILE = dofus.Constants.CLIPS_PATH + "hd20/objects.swf";
      }
      if(_loc2_ == "classic" || !_global.EMU_FRAMERATE_60)
      {
         // Animations 1.29, faites pour 20 images/s (EMU129-55)
         var _loc3_ = dofus.Constants.CLIPS_PATH + "classic/";
         dofus.Constants.CLIPS_PERSOS_PATH = _loc3_ + "sprites/";
         dofus.Constants.CHEVAUCHOR_PATH = _loc3_ + "sprites/chevauchor/";
         dofus.Constants.SPELLS_PATH = _loc3_ + "spells/";
         dofus.Constants.AURA_PATH = _loc3_ + "auras/";
         dofus.Constants.CINEMATICS_PATH = _loc3_ + "cinematics/";
         dofus.Constants.LOCAL_MAPS_PATH = _loc3_ + "maps/";
         dofus.Constants.MAP_HINTS_FILE = _loc3_ + "maps/hints.swf";
         dofus.Constants.MAP_DUNGEON_FILE = _loc3_ + "maps/dungeon.swf";
         dofus.Constants.EXTRA_PATH = _loc3_ + "extra/";
         dofus.Constants.DEMON_ANGEL_FILE = _loc3_ + "demonangel.swf";
         dofus.Constants.FALLEN_DEMON_ANGEL_FILE = _loc3_ + "fallenDemonAngel.swf";
         dofus.Constants.EFFECTSICON_FILE = _loc3_ + "effectsicons.swf";
         dofus.Constants.READY_FILE = _loc3_ + "ready.swf";
      }
   }
   function OptionsManager(oAPI)
   {
      super();
      _sSelf = this;
      this.initialize(oAPI);
   }
   static function getInstance()
   {
      return _sSelf;
   }
   function initialize(oAPI)
   {
      super.initialize(oAPI);
      mx.events.EventDispatcher.initialize(this);
      this._so = _global[dofus.Constants.GLOBAL_SO_OPTIONS_NAME];
      if(this._so.data.loaded == undefined)
      {
         this._so.clear();
      }
      this.convertHidingOptions();
      this.applyRetroDefaults();
      for(var k in DEFAULT_VALUES)
      {
         if(this._so.data[k] == undefined)
         {
            this._so.data[k] = DEFAULT_VALUES[k];
         }
      }
      this._so.flush();
      this.applySpellIconsPack(this._so.data.RemasteredSpellIconsPack);
      this.watchWindow();
   }
   function watchWindow()
   {
      // La page web ne répond que lorsque la fenêtre du jeu perd ou reprend la main. Dans le jeu installé, personne ne
      // répond : la demande échoue et le jeu se considère toujours au premier plan.
      var ref = this;
      var answer = new LoadVars();
      answer.onLoad = function(bSuccess)
      {
         if(bSuccess && this.active != undefined)
         {
            ref.setWindowActive(this.active == "1");
            ref.watchWindow();
         }
      };
      answer.load("window-activity?active=" + (!this._bWindowInactive ? 1 : 0));
   }
   // Une seule fois : une option restée à l'ancienne valeur par défaut prend celle de Dofus Retro (EMU129-150)
   function applyRetroDefaults()
   {
      var data = this._so.data;
      if(data.RetroDefaults == true)
      {
         return undefined;
      }
      for(var sOption in FORMER_DEFAULTS)
      {
         if(String(data[sOption]) == String(FORMER_DEFAULTS[sOption]))
         {
            delete data[sOption];
         }
      }
      data.RetroDefaults = true;
   }
   function convertHidingOptions()
   {
      var data = this._so.data;
      var isUsed = false;
      for(var former in FORMER_HIDING_OPTIONS)
      {
         isUsed = isUsed || data[former] == true;
      }
      for(var former in FORMER_HIDING_OPTIONS)
      {
         if(isUsed)
         {
            data[FORMER_HIDING_OPTIONS[former]] = data[former] == true;
         }
         delete data[former];
      }
      if(isUsed)
      {
         // Le joueur masquait déjà des éléments au premier plan : il garde exactement ce qu'il avait choisi
         data.AntiLagForeground = true;
         data.AntiLagHideStringCourse = false;
         data.AntiLagHidePoints = false;
         data.AntiLagHideEmotes = false;
         data.AntiLagOptimizeMovement = false;
      }
   }
   function setWindowActive(bActive)
   {
      if(this._bWindowInactive == !bActive)
      {
         return undefined;
      }
      this._bWindowInactive = !bActive;
      this.api.gfx.spritesVisibility.refreshAll();
   }
   function isOptimized(sKey)
   {
      return this.getOption("EnableAntiLag") && (this._bWindowInactive == true || this.getOption("AntiLagForeground")) && this.getOption(sKey) == true;
   }
   function applySpellIconsPack(sPack)
   {
      var _loc3_ = false;
      var _loc4_ = 0;
      while(_loc4_ < SPELL_ICONS_PACKS.length)
      {
         if(SPELL_ICONS_PACKS[_loc4_] == sPack)
         {
            _loc3_ = true;
            break;
         }
         _loc4_ = _loc4_ + 1;
      }
      if(!_loc3_)
      {
         sPack = SPELL_ICONS_PACKS[0];
      }
      // Tous les appels lisent SPELLS_ICONS_PATH au moment de charger l'icône : changer le dossier suffit
      // « Contrasté » = les icônes d'origine du client 1.29, restées à la racine de icons/ (EMU129-82)
      // Les icônes restent dans clips/spells/icons/ : SPELLS_PATH passe à clips/classic/spells/ pour les animations 1.29
      // (pack Classique, client de bureau), qui n'a pas d'icônes.
      if(sPack == "contrast")
      {
         dofus.Constants.SPELLS_ICONS_PATH = dofus.Constants.CLIPS_PATH + "spells/icons/";
      }
      else
      {
         dofus.Constants.SPELLS_ICONS_PATH = dofus.Constants.CLIPS_PATH + "spells/icons/" + sPack + "/";
      }
   }
   function refreshSpellIcons()
   {
      var _loc2_ = this.api.ui.getUIComponent("Banner").shortcuts;
      if(_loc2_ != undefined)
      {
         _loc2_.initData();
         _loc2_.updateCurrentTabInformations();
      }
   }
   function loadDefault()
   {
      var _loc2_ = this._so.data.language;
      this._so.clear();
      for(var k in DEFAULT_VALUES)
      {
         if(k == "ShortcutSetDefault")
         {
            this.setOption(k,this.api.kernel.KeyManager.getCurrentDefaultSet());
         }
         else
         {
            this.setOption(k,DEFAULT_VALUES[k]);
         }
      }
      this._so.data.language = _loc2_;
   }
   function setOption(sKey, mValue)
   {
      var _loc4_ = this.saveValue(sKey,mValue);
      if(this.applyOption(sKey,_loc4_))
      {
         this.dispatchEvent({type:"optionChanged",key:sKey,value:_loc4_});
      }
   }
   function getOption(sKey)
   {
      return this.loadValue(sKey);
   }
   function applyAllOptions()
   {
      var _loc2_ = this._so.data;
      for(var k in _loc2_)
      {
         this.applyOption(k,_loc2_[k]);
      }
   }
   function saveValue(sKey, mValue)
   {
      var _loc4_ = this._so.data;
      if(mValue == undefined)
      {
         if(typeof _loc4_[sKey] == "boolean")
         {
            _loc4_[sKey] = !_loc4_[sKey];
         }
         else
         {
            _loc4_[sKey] = true;
         }
      }
      else
      {
         _loc4_[sKey] = mValue;
      }
      this._so.flush();
      return _loc4_[sKey];
   }
   function loadValue(sKey)
   {
      return this._so.data[sKey];
   }
   function applyOption(sKey, mValue)
   {
      switch(sKey)
      {
         case "Grid":
            if(mValue == true)
            {
               this.api.gfx.drawGrid();
            }
            else
            {
               this.api.gfx.removeGrid();
            }
            break;
         case "BannerLayoutLocked":
            this.api.ui.getUIComponent("Banner").buttons.locked = mValue;
            break;
         case "BannerLayout":
            if(mValue == "")
            {
               this.api.ui.getUIComponent("Banner").buttons.reload();
            }
            break;
         case "Transparency":
            this.api.gfx.setSpriteGhostView(mValue);
            break;
         case "SpriteInfos":
            if(mValue == false)
            {
               this.api.ui.unloadUIComponent("SpriteInfos");
               this.setOption("SpriteMove",false);
            }
            break;
         case "SpriteMove":
            if(mValue == false)
            {
               this.api.gfx.clearZoneLayer("move");
            }
            else if(this.loadValue("SpriteInfos") == false)
            {
               this.setOption("SpriteInfos",true);
            }
            break;
         case "MapInfos":
            if(mValue == true)
            {
               this.api.ui.loadUIComponent("MapInfos","MapInfos",undefined,{bForceLoad:true});
            }
            else
            {
               this.api.ui.unloadUIComponent("MapInfos");
            }
            break;
         case "AutoHideSmiley":
            break;
         case "StringCourse":
            if(mValue == false)
            {
               this.api.ui.unloadUIComponent("StringCourse");
            }
            break;
         case "PointsOverHead":
         case "ChatEffects":
         case "CreaturesMode":
         case "GuildMessageSound":
         case "StartTurnSound":
         case "BannerShortcuts":
         case "TipsOnStart":
         case "DebugSizeIndex":
         case "ServerPortIndex":
         case "ViewAllMonsterInGroup":
            break;
         case "Buff":
            if(mValue)
            {
               this.api.ui.loadUIComponent("Buff","Buff");
            }
            else
            {
               this.api.ui.unloadUIComponent("Buff");
            }
            break;
         case "DisplayStyle":
            this.api.kernel.setDisplayStyle(mValue);
            break;
         case "WidescreenPanelOnRight":
         case "LimitWidescreenPanelWidth":
         case "DarkChat":
            this.api.ui.getUIComponent("Banner").updateDisplayStyle();
            break;
         case "DefaultQuality":
            this.api.kernel.setQuality(mValue);
            break;
         case "DisplayAchievementButton":
            this.api.datacenter.Player.Achievements.refreshRewardsButton();
            break;
         case "MovableBar":
            this.api.ui.getUIComponent("Banner").displayMovableBar(mValue && (this.api.datacenter.Game.isFight || !this.getOption("HideSpellBar")));
            break;
         case "HideSpellBar":
            this.api.ui.getUIComponent("Banner").displayMovableBar(this.getOption("MovableBar") && (this.api.datacenter.Game.isFight || !mValue));
            break;
         case "MovableBarSize":
            this.api.ui.getUIComponent("Banner").setMovableBarSize(mValue);
            break;
         case "ShortcutSet":
            this.api.kernel.KeyManager.onSetChange(mValue);
            break;
         case "CharacterPreview":
            this.api.ui.getUIComponent("Inventory").showCharacterPreview(mValue);
            break;
         case "AudioMusicVol":
            this.api.kernel.AudioManager.musicVolume = mValue;
            break;
         case "AudioEffectVol":
            this.api.kernel.AudioManager.effectVolume = mValue;
            break;
         case "AudioEnvVol":
            this.api.kernel.AudioManager.environmentVolume = mValue;
            break;
         case "AudioMusicMute":
            this.api.kernel.AudioManager.musicMute = mValue;
            break;
         case "AudioEffectMute":
            this.api.kernel.AudioManager.effectMute = mValue;
            break;
         case "AudioEnvMute":
            this.api.kernel.AudioManager.environmentMute = mValue;
            break;
         case "RemasteredSpellIconsPack":
            this.applySpellIconsPack(mValue);
            this.refreshSpellIcons();
            break;
         case "NightMode":
            this.api.kernel.NightManager.setState();
            break;
         case "TargetCellOnly":
            this.api.gfx.refreshTargetCellOnly();
            break;
         case "ColorfulTactic":
            this.api.gfx.refreshTacticalColors();
            break;
         case "GlowOnCurrentPlayer":
            this.api.gfx.showCurrentPlayerGlow();
            break;
         case "EnableAntiLag":
         case "AntiLagForeground":
         case "AntiLagHideTimeline":
         case "AntiLagHideSpritesFight":
         case "AntiLagHideSpritesExceptPartyMembers":
         case "AntiLagHideMerchants":
         case "AntiLagHideChildMonsters":
            this.api.gfx.spritesVisibility.refreshAll();
            break;
         case "HideSpritesUIFullscreen":
            this.api.gfx.spritesVisibility.refreshSprites();
            break;
         case "HideInventoryItemsCornerIcon":
            this.api.datacenter.Player.Inventory.dispatchEvent({type:"modelChanged",eventName:"updateAll"});
            break;
         case "TimestampInChat":
            this.api.kernel.ChatManager.refresh();
      }
      return true;
   }
}
