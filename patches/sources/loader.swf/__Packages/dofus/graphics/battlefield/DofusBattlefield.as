class dofus.graphics.battlefield.DofusBattlefield extends ank.battlefield.Battlefield
{
   static var CREATURE_GFX = "900";
   static var BOSS_CREATURE_GFX = "901";
   static var ALLIED_SUMMON_CREATURE_GFX = "902";
   static var ENEMY_SUMMON_CREATURE_GFX = "903";
   static var CAWOTTE_CREATURE_GFX = "904";
   static var TREE_CREATURE_GFX = "905";
   static var CAWOTTE_GFX = 1277;
   static var TREE_GFX = 1183;
   var _sTimelineItemID;
   var _bCellOverForwarded;
   var _mcGlowing;
   var _mcRollOverObject;
   var _mcRollOverSprite;
   var _nCellInteraction;
   var _nPointsInterval;
   var _oCellSprite;
   var _oAPI;
   var _oPointsBuffer;
   var dispatchEvent;
   var mapHandler;
   static var POINTS_GROUPING_DELAY = 50;
   // « Ouvrir » un coffre et « Fouiller » une poubelle
   static var SKILL_OPEN_STORAGE = 104;
   static var SKILL_SEARCH_STORAGE = 153;
   // Objets de carte qui marquent une sortie
   static var TRIGGER_OBJECTS = [1029,1030,4088];
   var _bMapSpritesHidden = false;
   var _bMonsterTooltips = false;
   var _nLastTriggersTime = 0;
   function DofusBattlefield()
   {
      super();
   }
   function get api()
   {
      return this._oAPI;
   }
   function initialize(oDatacenter, sGroundFile, sObjectFile, sAccessoriesPath, oAPI)
   {
      super.initialize(oDatacenter,sGroundFile,sObjectFile,sAccessoriesPath);
      mx.events.EventDispatcher.initialize(this);
      this._oAPI = oAPI;
   }
   function addSpriteOverHeadItem(sID, sLayerName, className, aArgs, nDelay, bEvenInMove)
   {
      // Vitalité en barre de vie au survol, comme dans Dofus Retro (EMU129-61). core.swf redéfinit onSpriteRollOver :
      // le texte qu'il demande est donc remplacé ici.
      var _loc8_ = this.api.datacenter.Sprites.getItemAt(sID);
      var _loc9_ = className == dofus.graphics.battlefield.GuildOverHead ? 3 : 1;
      if(sLayerName == "text" && (_loc8_.LP != undefined && (this.api.datacenter.Game.isRunning && this.api.kernel.OptionsManager.getOption("ViewHPAsBar"))) && (className == dofus.graphics.battlefield.TextOverHead || className == dofus.graphics.battlefield.GuildOverHead))
      {
         className = dofus.graphics.battlefield.HealthBarOverHead;
         aArgs = [_loc8_,aArgs[_loc9_],aArgs[_loc9_ != 3 ? 3 : 4]];
      }
      super.addSpriteOverHeadItem(sID,sLayerName,className,aArgs,nDelay,bEvenInMove);
   }
   function activarModoTactico(bActive)
   {
      // Bouton du mode tactique : remplace la méthode de core.swf par le mode de Dofus Retro (EMU129-127)
      if(this.isMapBuild)
      {
         this.mapHandler.setTacticalMode(bActive);
      }
   }
   function refreshTacticalColors()
   {
      this.mapHandler.refreshTacticalMode();
   }
   function isHiddenAnimation(sAnimation)
   {
      if(!this.api.datacenter.Game.isFight)
      {
         return false;
      }
      switch(String(sAnimation).toLowerCase())
      {
         case "hit":
            return this.api.kernel.OptionsManager.isOptimized("AntiLagHideHit");
         case "die":
            return this.api.kernel.OptionsManager.isOptimized("AntiLagHideDie");
         default:
            return false;
      }
   }
   function spriteLaunchVisualEffect(sID, oEffectData, nCellNum, nDisplayType, mSpriteAnimation, sTargetID, oSpriteToHideDuringAnimation, bForceVisible)
   {
      if(this.api.datacenter.Game.isFight && this.api.kernel.OptionsManager.isOptimized("AntiLagHideSpellAnimation"))
      {
         return undefined;
      }
      super.spriteLaunchVisualEffect(sID,oEffectData,nCellNum,nDisplayType,mSpriteAnimation,sTargetID,oSpriteToHideDuringAnimation,bForceVisible);
   }
   function addSpriteExtraClipOnTimer(sID, sFile, nColor, bTop, nDuration)
   {
      if(sFile == dofus.Constants.CRITICAL_HIT_XTRA_FILE && this.api.kernel.OptionsManager.isOptimized("AntiLagHideCriticalHit"))
      {
         return undefined;
      }
      super.addSpriteExtraClipOnTimer(sID,sFile,nColor,bTop,nDuration);
   }
   function addSprite(sID, oSprite)
   {
      super.addSprite(sID,oSprite);
      if(this.api.datacenter.Game.isCreatureMode)
      {
         this.setSpriteCreatureMode(this.api.datacenter.Sprites.getItemAt(sID),true);
      }
      this.applyVisibility(this.api.datacenter.Sprites.getItemAt(sID));
   }
   function addLinkedSprite(sID, sParentID, nChildIndex, oSprite)
   {
      super.addLinkedSprite(sID,sParentID,nChildIndex,oSprite);
      this.applyVisibility(this.api.datacenter.Sprites.getItemAt(sID));
   }
   function refreshOptimizations()
   {
      this.refreshSpritesVisibility();
      this.refreshFightersVisibility();
      this.refreshTimelineVisibility();
   }
   function applyVisibility(oSprite)
   {
      oSprite.isOptimizedOut = this.isOptimizedOut(oSprite);
      if(oSprite.isOptimizedOut)
      {
         oSprite.mc.setVisible(false);
      }
   }
   function refreshSpritesVisibility()
   {
      var _loc2_ = this.api.datacenter.Sprites.getItems();
      var _loc3_;
      for(var k in _loc2_)
      {
         // Seuls les personnages dont l'état change sont touchés : les autres peuvent être cachés pour une autre raison
         _loc3_ = this.isOptimizedOut(_loc2_[k]);
         if(_loc3_ != (_loc2_[k].isOptimizedOut == true))
         {
            _loc2_[k].isOptimizedOut = _loc3_;
            _loc2_[k].mc.setVisible(!_loc3_);
         }
      }
   }
   function isOptimizedOut(oSprite)
   {
      // Hors combat, comme dans Dofus Retro (EMU129-136) : derrière une grande fenêtre, ou en arrière-plan selon les options
      if(oSprite == undefined || (this.api.datacenter.Game.isFight || oSprite.id == this.api.datacenter.Player.ID))
      {
         return false;
      }
      var _loc3_ = this.api.kernel.OptionsManager;
      if(oSprite.linkedParent != undefined)
      {
         return this.isOptimizedOut(oSprite.linkedParent) || oSprite instanceof dofus.datacenter.MonsterGroup && _loc3_.isOptimized("AntiLagHideChildMonsters");
      }
      var _loc4_ = this._bMapSpritesHidden || this.api.ui.isScreenCovered() && _loc3_.getOption("HideSpritesUIFullscreen");
      if(oSprite instanceof dofus.datacenter.OfflineCharacter)
      {
         return _loc4_ || _loc3_.isOptimized("AntiLagHideMerchants");
      }
      if(oSprite instanceof dofus.datacenter.Character)
      {
         return _loc4_ || _loc3_.isOptimized("AntiLagHideSpritesExceptPartyMembers") && !this.isPartyMember(oSprite.id);
      }
      return _loc4_ && (oSprite instanceof dofus.datacenter.MonsterGroup || oSprite instanceof dofus.datacenter.PrismSprite);
   }
   // Touche tenue : la carte sans personnages, marchands, groupes de monstres ni prismes (Dofus Retro, EMU129-150)
   function hideMapSprites(bHide)
   {
      if(this._bMapSpritesHidden == bHide || bHide && (this.api.datacenter.Game.isFight || this.api.kernel.TutorialManager.isTutorialMode))
      {
         return undefined;
      }
      this._bMapSpritesHidden = bHide;
      this.refreshSpritesVisibility();
   }
   // Touche tenue : le nom et les niveaux de tous les groupes de monstres de la carte (Dofus Retro, EMU129-150)
   function showMonsterTooltips(bShow)
   {
      if(this._bMonsterTooltips == bShow || bShow && (this.api.datacenter.Game.isFight || this.api.kernel.TutorialManager.isTutorialMode))
      {
         return undefined;
      }
      this._bMonsterTooltips = bShow;
      var oSprites = this.api.datacenter.Sprites.getItems();
      for(var sID in oSprites)
      {
         var oSprite = oSprites[sID];
         if(oSprite instanceof dofus.datacenter.MonsterGroup && !oSprite.hasParent)
         {
            if(bShow)
            {
               this.onSpriteRollOver(oSprite.mc);
               this.selectSprite(oSprite.id,false);
            }
            else
            {
               this.onSpriteRollOut(oSprite.mc);
            }
         }
      }
   }
   // Un drapeau sur chaque sortie de la carte (Dofus Retro, EMU129-150)
   function showMapTriggers()
   {
      if(this.api.datacenter.Game.isFight || getTimer() - this._nLastTriggersTime < dofus.Constants.CLICK_MIN_DELAY)
      {
         return undefined;
      }
      this._nLastTriggersTime = getTimer();
      var oCells = this.mapHandler.getCellsData();
      for(var i in oCells)
      {
         var oCell = oCells[i];
         if(oCell.active && (this.isTriggerObject(oCell.layerObject1Num) || this.isTriggerObject(oCell.layerObject2Num)))
         {
            var oEffect = new ank.battlefield.datacenter.VisualEffect();
            oEffect.file = dofus.Constants.CLIPS_PATH + "flag.swf";
            oEffect.bInFrontOfSprite = true;
            oEffect.bTryToBypassContainerColor = true;
            this.visualEffectHandler.addEffect(this.api.datacenter.Player.data,oEffect,Number(oCell.num),11,undefined,true);
         }
      }
   }
   function isTriggerObject(nObjectID)
   {
      var i = 0;
      while(i < TRIGGER_OBJECTS.length)
      {
         if(TRIGGER_OBJECTS[i] == nObjectID)
         {
            return true;
         }
         i++;
      }
      return false;
   }
   function endMapPreview()
   {
      this.showMonsterTooltips(false);
      this.hideMapSprites(false);
   }
   function isPartyMember(sID)
   {
      var _loc3_ = this.api.ui.getUIComponent("Party").getMember(sID);
      return _loc3_ != undefined && _loc3_ != null;
   }
   function refreshFightersVisibility()
   {
      if(!this.api.datacenter.Game.isRunning)
      {
         return undefined;
      }
      // Même masquage que le bouton de combat : les cercles d'équipe restent visibles
      if(this.api.datacenter.Basics.gfx_isSpritesHidden || this.api.kernel.OptionsManager.isOptimized("AntiLagHideSpritesFight"))
      {
         this.spriteHandler.maskAllSprites();
      }
      else
      {
         this.spriteHandler.unmaskAllSprites();
      }
   }
   function refreshTimelineVisibility()
   {
      this.api.ui.getUIComponent("Timeline")._visible = !this.api.kernel.OptionsManager.isOptimized("AntiLagHideTimeline");
   }
   function showCurrentPlayerGlow()
   {
      this._mcGlowing.setGlow();
      delete this._mcGlowing;
      var _loc2_ = this.api.datacenter.Sprites.getItemAt(this.api.datacenter.Game.currentPlayerID);
      if(this.api.datacenter.Game.isRunning && _loc2_ != undefined && this.api.kernel.OptionsManager.getOption("GlowOnCurrentPlayer"))
      {
         this._mcGlowing = _loc2_.mc;
         this._mcGlowing.setGlow(dofus.Constants.TEAMS_COLOR[_loc2_.Team]);
      }
   }
   function isTargetCellOnly()
   {
      return this.api.datacenter.Game.isRunning && this.api.kernel.OptionsManager.getOption("TargetCellOnly");
   }
   function setInteraction(nState)
   {
      // Sélection par case (EMU129-61) : les combattants laissent passer la souris et la case les désigne
      switch(nState)
      {
         case ank.battlefield.Constants.INTERACTION_CELL_NONE:
         case ank.battlefield.Constants.INTERACTION_CELL_RELEASE:
         case ank.battlefield.Constants.INTERACTION_CELL_OVER_OUT:
         case ank.battlefield.Constants.INTERACTION_CELL_RELEASE_OVER_OUT:
            this._nCellInteraction = nState;
      }
      if(this.isTargetCellOnly())
      {
         switch(nState)
         {
            case ank.battlefield.Constants.INTERACTION_CELL_NONE:
               nState = ank.battlefield.Constants.INTERACTION_CELL_OVER_OUT;
               break;
            case ank.battlefield.Constants.INTERACTION_CELL_RELEASE:
               nState = ank.battlefield.Constants.INTERACTION_CELL_RELEASE_OVER_OUT;
               break;
            case ank.battlefield.Constants.INTERACTION_SPRITE_RELEASE:
            case ank.battlefield.Constants.INTERACTION_SPRITE_OVER_OUT:
            case ank.battlefield.Constants.INTERACTION_SPRITE_RELEASE_OVER_OUT:
               nState = ank.battlefield.Constants.INTERACTION_SPRITE_NONE;
         }
      }
      super.setInteraction(nState);
   }
   function refreshTargetCellOnly()
   {
      if(!this.api.datacenter.Game.isRunning)
      {
         return undefined;
      }
      this.setInteraction(ank.battlefield.Constants.INTERACTION_SPRITE_RELEASE_OVER_OUT);
      this.setInteraction(this._nCellInteraction);
   }
   function addSpritePoints(sID, sValue, nColor, bGrouped)
   {
      if(!this.api.kernel.OptionsManager.getOption("PointsOverHead") || this.api.kernel.OptionsManager.isOptimized("AntiLagHidePoints"))
      {
         return undefined;
      }
      if(bGrouped || (!this.api.datacenter.Game.isFight || !this.api.kernel.OptionsManager.getOption("RegroupDamage")))
      {
         super.addSpritePoints(sID,sValue,nColor);
         return undefined;
      }
      // Dégâts regroupés, comme dans Dofus Retro (EMU129-61) : une seule valeur par couleur pour les coups d'une même action
      if(this._oPointsBuffer == undefined)
      {
         this._oPointsBuffer = new Object();
      }
      var _loc6_ = sID + "|" + nColor;
      if(this._oPointsBuffer[_loc6_] == undefined)
      {
         this._oPointsBuffer[_loc6_] = {id:sID,color:nColor,value:0};
      }
      this._oPointsBuffer[_loc6_].value += Number(sValue);
      _global.clearInterval(this._nPointsInterval);
      this._nPointsInterval = _global.setInterval(this,"showGroupedPoints",POINTS_GROUPING_DELAY);
   }
   function showGroupedPoints()
   {
      _global.clearInterval(this._nPointsInterval);
      var _loc2_ = this._oPointsBuffer;
      this._oPointsBuffer = new Object();
      var _loc3_;
      for(var k in _loc2_)
      {
         _loc3_ = _loc2_[k];
         if(_loc3_.value != 0 && this.api.datacenter.Sprites.getItemAt(_loc3_.id) != undefined)
         {
            this.addSpritePoints(_loc3_.id,String(_loc3_.value),_loc3_.color,true);
         }
      }
   }
   function onInitError()
   {
      _root.onCriticalError(this.api.lang.getText("CRITICAL_ERROR_LOADING_BATTLEFIELD"));
   }
   function onMapLoaded()
   {
      var _loc2_ = this.api.datacenter.Map;
      this.api.ui.unloadUIComponent("CenterText");
      this.api.ui.unloadUIComponent("CenterTextMap");
      this.api.ui.unloadUIComponent("FightsInfos");
      this.setInteraction(ank.battlefield.Constants.INTERACTION_NONE);
      this.setInteraction(ank.battlefield.Constants.INTERACTION_CELL_RELEASE);
      this.setInteraction(ank.battlefield.Constants.INTERACTION_SPRITE_RELEASE_OVER_OUT);
      if(this.api.datacenter.Game.isFight)
      {
         this.setInteraction(ank.battlefield.Constants.INTERACTION_OBJECT_NONE);
      }
      else
      {
         this.setInteraction(ank.battlefield.Constants.INTERACTION_OBJECT_RELEASE_OVER_OUT);
      }
      this.api.datacenter.Game.setInteractionType("move");
      this.api.datacenter.Game.isInCreaturesMode = false;
      this.api.network.Game.getExtraInformations();
      this.api.ui.unloadLastUIAutoHideComponent();
      this.api.ui.removePopupMenu();
      this.api.ui.getUIComponent("MapInfos").update();
      var _loc3_ = _loc2_.subarea;
      var _loc4_;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      if(_loc3_ != this.api.datacenter.Basics.gfx_lastSubarea)
      {
         _loc4_ = this.api.datacenter.Subareas.getItemAt(_loc3_);
         _loc5_ = new String();
         _loc6_ = new String();
         _loc7_ = this.api.lang.getMapAreaText(_loc2_.area).n;
         if(_loc4_ == undefined)
         {
            _loc6_ = String(this.api.lang.getMapSubAreaText(_loc3_).n).substr(0,2) != "//" ? this.api.lang.getMapSubAreaText(_loc3_).n : String(this.api.lang.getMapSubAreaText(_loc3_).n).substr(2);
            if(_loc7_ != _loc6_)
            {
               _loc5_ = _loc7_ + "\n(" + _loc6_ + ")";
            }
            else
            {
               _loc5_ = _loc7_;
            }
         }
         else
         {
            _loc6_ = _loc4_.name;
            _loc5_ = _loc4_.name + " (" + _loc4_.alignment.name + ")";
            if(_loc7_ != _loc6_)
            {
               _loc5_ = _loc7_ + "\n(" + _loc6_ + ")\n" + _loc4_.alignment.name;
            }
            else
            {
               _loc5_ = _loc7_ + "\n" + _loc4_.alignment.name;
            }
         }
         if(!this.api.kernel.TutorialManager.isTutorialMode)
         {
            this.api.ui.loadUIComponent("CenterText","CenterText",{text:_loc5_,background:false,timer:2000},{bForceLoad:true});
         }
         this.api.datacenter.Basics.gfx_lastSubarea = _loc3_;
      }
      var _loc8_;
      var _loc9_;
      var _loc10_;
      var _loc11_;
      var _loc12_;
      var _loc13_;
      if(this.api.datacenter.Player.isAtHome(_loc2_.id))
      {
         _loc8_ = new Array();
         _loc9_ = this.api.lang.getHousesIndoorSkillsText();
         _loc10_ = 0;
         while(_loc10_ < _loc9_.length)
         {
            _loc11_ = new dofus.datacenter.Skill(_loc9_[_loc10_]);
            _loc8_.push(_loc11_);
            _loc10_ = _loc10_ + 1;
         }
         _loc12_ = this.api.lang.getHousesMapText(_loc2_.id);
         if(_loc12_ != undefined)
         {
            _loc13_ = this.api.datacenter.Houses.getItemAt(_loc12_);
            this.api.ui.loadUIComponent("HouseIndoor","HouseIndoor",{skills:_loc8_,house:_loc13_},{bStayIfPresent:true});
         }
         this.api.ui.getUIComponent("MapInfos")._visible = false;
      }
      else
      {
         this.api.ui.unloadUIComponent("HouseIndoor");
      }
      if(this.api.kernel.OptionsManager.getOption("Grid") == true)
      {
         this.api.gfx.drawGrid();
      }
      else
      {
         this.api.gfx.removeGrid();
      }
      this.api.ui.getUIComponent("Banner").setCircleXtraParams({currentCoords:[_loc2_.x,_loc2_.y]});
      if(Number(_loc2_.ambianceID) > 0)
      {
         this.api.sounds.playEnvironment(_loc2_.ambianceID);
      }
      if(Number(_loc2_.musicID) > 0)
      {
         this.api.sounds.playMusic(_loc2_.musicID,true);
      }
      // L'ancien code laissait la carte sans effet après un passage à l'intérieur (EMU129-61)
      this.api.kernel.NightManager.setState();
      var _loc14_ = Array(this.api.lang.getMapText(_loc2_.id).p);
      var _loc15_ = 0;
      var _loc16_;
      var _loc17_;
      var _loc19_;
      var _loc20_;
      while(_loc14_.length > _loc15_)
      {
         _loc16_ = _loc14_[_loc15_][0];
         _loc17_ = _loc14_[_loc15_][1];
         _loc18_ = _loc14_[_loc15_][2];
         if(!dofus.utils.criterions.CriterionManager.fillingCriterions(_loc18_))
         {
            _loc19_ = this.api.gfx.mapHandler.getCellData(_loc17_);
            _loc20_ = 0;
            while(_loc20_ < _loc16_.length)
            {
               if(_loc19_.layerObject1Num == _loc16_[_loc20_])
               {
                  _loc19_.mcObject1._visible = false;
               }
               if(_loc19_.layerObject2Num == _loc16_[_loc20_])
               {
                  _loc19_.mcObject2._visible = false;
               }
               _loc20_ = _loc20_ + 1;
            }
         }
         _loc15_ = _loc15_ + 1;
      }
      this.dispatchEvent({type:"mapLoaded"});
   }
   function onCellRelease(mcCell)
   {
      if(this.api.kernel.TutorialManager.isTutorialMode)
      {
         this.api.kernel.TutorialManager.onWaitingCase({code:"CELL_RELEASE",params:[mcCell.num]});
         return false;
      }
      var _loc3_;
      var _loc4_;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      var _loc9_;
      switch(this.api.datacenter.Game.interactionType)
      {
         case 1:
            _loc3_ = this.api.datacenter.Player.data;
            _loc4_ = false;
            _loc5_ = this.api.datacenter.Player.canMoveInAllDirections;
            if(this.api.datacenter.Player.InteractionsManager.calculatePath(this.mapHandler,mcCell.num,true,this.api.datacenter.Game.isFight,false,_loc5_))
            {
               if(this.api.datacenter.Game.isFight)
               {
                  _loc4_ = true;
               }
               else
               {
                  _loc4_ = this.api.datacenter.Basics.interactionsManager_path[this.api.datacenter.Basics.interactionsManager_path.length - 1].num == mcCell.num;
               }
            }
            if(!this.api.datacenter.Game.isFight && !_loc4_)
            {
               if(this.api.datacenter.Player.InteractionsManager.calculatePath(this.mapHandler,mcCell.num,true,this.api.datacenter.Game.isFight,true,_loc5_))
               {
                  _loc4_ = true;
               }
            }
            if(_loc4_)
            {
               if(getTimer() - this.api.datacenter.Basics.gfx_lastActionTime < dofus.Constants.CLICK_MIN_DELAY)
               {
                  ank.utils.Logger.err("T trop rapide du clic");
                  return null;
               }
               this.api.datacenter.Basics.gfx_lastActionTime = getTimer();
               if(this.api.datacenter.Basics.interactionsManager_path.length != 0)
               {
                  _loc6_ = ank.battlefield.utils.Compressor.compressPath(this.api.datacenter.Basics.interactionsManager_path);
                  if(_loc6_ != undefined)
                  {
                     _loc3_.GameActionsManager.transmittingMove(1,[_loc6_]);
                     delete this.api.datacenter.Basics.interactionsManager_path;
                  }
               }
               return true;
            }
            return false;
         case 2:
            if(this.api.datacenter.Player.currentUseObject != null && this.api.datacenter.Basics.gfx_canLaunch == true)
            {
               _loc7_ = this.api.datacenter.Player.data;
               _loc7_.GameActionsManager.transmittingOther(300,[this.api.datacenter.Player.currentUseObject.ID,mcCell.num]);
               this.api.datacenter.Player.currentUseObject = null;
            }
            else if(this.api.datacenter.Basics.spellManager_errorMsg != undefined)
            {
               this.api.kernel.showMessage(undefined,this.api.datacenter.Basics.spellManager_errorMsg,"ERROR_CHAT");
               delete this.api.datacenter.Basics.spellManager_errorMsg;
            }
            this.api.ui.removeCursor();
            this.api.kernel.GameManager.lastSpellLaunch = getTimer();
            this.api.datacenter.Game.setInteractionType("move");
            break;
         case 3:
            if(this.api.datacenter.Player.currentUseObject != null && this.api.datacenter.Basics.gfx_canLaunch == true)
            {
               _loc8_ = this.api.datacenter.Player.data;
               _loc8_.GameActionsManager.transmittingOther(303,[mcCell.num]);
               this.api.datacenter.Player.currentUseObject = null;
            }
            this.api.ui.removeCursor();
            this.api.kernel.GameManager.lastSpellLaunch = getTimer();
            this.api.datacenter.Game.setInteractionType("move");
            break;
         case 4:
            _loc9_ = this.mapHandler.getCellData(mcCell.num).spriteOnID;
            if(_loc9_ == undefined)
            {
               this.api.network.Game.setPlayerPosition(mcCell.num);
            }
            break;
         case 5:
            if(this.api.datacenter.Player.currentUseObject != null && this.api.datacenter.Basics.gfx_canLaunch == true)
            {
               this.api.network.Items.use(this.api.datacenter.Player.currentUseObject.ID,this.mapHandler.getCellData(mcCell.num).spriteOnID,mcCell.num);
            }
            this.api.gfx.setInteraction(ank.battlefield.Constants.INTERACTION_CELL_RELEASE);
            this.api.gfx.clearPointer();
            this.unSelect(true);
            this.api.datacenter.Player.reset();
            this.api.ui.removeCursor();
            this.api.datacenter.Game.setInteractionType("move");
            break;
         case 6:
            if(this.api.datacenter.Game.isFight)
            {
               if(mcCell.num != undefined)
               {
                  this.api.network.Game.setFlag(mcCell.num);
               }
               this.api.gfx.clearPointer();
               this.api.gfx.unSelectAllButOne("startPosition");
               this.api.ui.removeCursor();
               if(this.api.datacenter.Game.isRunning && this.api.datacenter.Game.currentPlayerID == this.api.datacenter.Player.ID)
               {
                  this.api.gfx.setInteraction(ank.battlefield.Constants.INTERACTION_CELL_RELEASE_OVER_OUT);
                  this.api.datacenter.Game.setInteractionType("move");
               }
               else
               {
                  this.api.gfx.setInteraction(ank.battlefield.Constants.INTERACTION_CELL_RELEASE);
                  this.api.datacenter.Game.setInteractionType("place");
               }
            }
         default:
            return;
      }
   }
   function onCellRollOver(mcCell)
   {
      var _loc13_;
      if(!this._bCellOverForwarded && this.isTargetCellOnly())
      {
         _loc13_ = this.api.datacenter.Sprites.getItemAt(this.mapHandler.getCellData(mcCell.num).spriteOnID);
         if(_loc13_ != undefined)
         {
            // Le survol du combattant rappelle celui de sa case
            this._oCellSprite = _loc13_;
            this._bCellOverForwarded = true;
            this.onSpriteRollOver(_loc13_.mc);
            this._bCellOverForwarded = false;
            return undefined;
         }
      }
      if(this.api.kernel.TutorialManager.isTutorialMode)
      {
         this.api.kernel.TutorialManager.onWaitingCase({code:"CELL_OVER",params:[mcCell.num]});
         return undefined;
      }
      if(this.api.datacenter.Game.isRunning && (!this.api.datacenter.Player.isCurrentPlayer && this.api.datacenter.Game.interactionType != 6))
      {
         return undefined;
      }
      var _loc3_;
      var _loc4_;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      var _loc9_;
      var _loc10_;
      var _loc11_;
      var _loc12_;
      switch(this.api.datacenter.Game.interactionType)
      {
         case 1:
            _loc3_ = this.api.datacenter.Player;
            _loc4_ = _loc3_.data;
            _loc5_ = this.mapHandler.getCellData(mcCell.num).spriteOnID;
            _loc6_ = this.api.datacenter.Sprites.getItemAt(_loc5_);
            if(_loc6_ != undefined)
            {
               this.showSpriteInfosIfWeNeed(_loc6_);
            }
            if(ank.battlefield.utils.Pathfinding.checkRange(this.mapHandler,_loc4_.cellNum,mcCell.num,false,0,_loc4_.MP,0))
            {
               this.api.datacenter.Player.InteractionsManager.setState(this.api.datacenter.Game.isFight);
               this.api.datacenter.Player.InteractionsManager.calculatePath(this.mapHandler,mcCell.num,false,this.api.datacenter.Game.isFight);
            }
            else
            {
               delete this.api.datacenter.Basics.interactionsManager_path;
            }
            break;
         case 2:
         case 3:
            _loc7_ = this.api.datacenter.Player;
            _loc8_ = _loc7_.data;
            _loc9_ = _loc8_.cellNum;
            _loc10_ = _loc7_.currentUseObject;
            _loc11_ = _loc7_.SpellsManager;
            _loc12_ = !_loc10_.canBoostRange ? 0 : _loc8_.CharacteristicsManager.getModeratorValue(19) + _loc7_.RangeModerator;
            this.api.datacenter.Basics.gfx_canLaunch = _loc11_.checkCanLaunchSpellOnCell(this.mapHandler,_loc10_,this.mapHandler.getCellData(mcCell.num),_loc12_);
            if(this.api.datacenter.Basics.gfx_canLaunch)
            {
               this.api.ui.setCursorForbidden(false);
               this.drawPointer(mcCell.num);
            }
            else
            {
               this.api.ui.setCursorForbidden(true,dofus.Constants.FORBIDDEN_FILE);
            }
            break;
         case 5:
         case 6:
            this.api.datacenter.Basics.gfx_canLaunch = true;
            this.api.ui.setCursorForbidden(false);
            this.drawPointer(mcCell.num);
         default:
            return;
      }
   }
   function onCellRollOut(mcCell)
   {
      var _loc3_;
      if(!this._bCellOverForwarded && this._oCellSprite != undefined)
      {
         _loc3_ = this._oCellSprite;
         delete this._oCellSprite;
         this._bCellOverForwarded = true;
         this.onSpriteRollOut(_loc3_.mc);
         this._bCellOverForwarded = false;
      }
      if(this.api.kernel.TutorialManager.isTutorialMode)
      {
         this.api.kernel.TutorialManager.onWaitingCase({code:"CELL_OUT",params:[mcCell.num]});
         return undefined;
      }
      if(this.api.datacenter.Game.isRunning && (!this.api.datacenter.Player.isCurrentPlayer && this.api.datacenter.Game.interactionType != 6))
      {
         return undefined;
      }
      switch(this.api.datacenter.Game.interactionType)
      {
         case 1:
            this.hideSpriteInfos();
            this.unSelect(true);
            break;
         case 2:
         case 3:
            this.api.ui.setCursorForbidden(true,dofus.Constants.FORBIDDEN_FILE);
            this.hidePointer();
            this.api.datacenter.Basics.gfx_canLaunch = false;
            this.hideSpriteInfos();
            break;
         case 5:
         case 6:
            this.api.ui.setCursorForbidden(true,dofus.Constants.FORBIDDEN_FILE);
            this.api.datacenter.Basics.gfx_canLaunch = false;
            this.hidePointer();
         default:
            return;
      }
   }
   // Sprite et objet du décor sous la souris, pour le clic droit (EMU129-132). Leur place est vérifiée : retirés de la
   // carte pendant le survol, ils n'ont pas reçu onRollOut.
   function getRollOverSprite()
   {
      return this.checkRollOver(this._mcRollOverSprite);
   }
   function getRollOverObject()
   {
      return this.checkRollOver(this._mcRollOverObject);
   }
   function checkRollOver(mcTarget)
   {
      return !mcTarget.hitTest(_root._xmouse,_root._ymouse,false) ? undefined : mcTarget;
   }
   function setRollOverSprite(mcSprite, bRollOver)
   {
      this._mcRollOverSprite = !bRollOver ? undefined : mcSprite;
   }
   // Clic droit, ou Maj + clic : l'action directe, sans passer par le menu, comme dans Dofus Retro (EMU129-132)
   // Groupe de monstres : l'attaquer ou voir ses monstres dans l'encyclopédie (Dofus Retro, EMU129-147)
   function showMonsterGroupMenu(oGroup, mcCell)
   {
      var sTitle = this.api.lang.getText("MONSTER");
      sTitle = sTitle.charAt(0).toUpperCase() + sTitle.substr(1);
      var oMenu = this.api.ui.createPopupMenu();
      oMenu.addStaticItem(ank.utils.PatternDecoder.combine(sTitle,null,oGroup.monsterIDs.length < 2));
      oMenu.addItem(this.api.lang.getText("ATTACK"),this,this.onCellRelease,[mcCell]);
      oMenu.addItem(this.api.lang.getText("ENCYCLOPEDIA_BESTIARY"),dofus.graphics.gapi.ui.Encyclopedia,dofus.graphics.gapi.ui.Encyclopedia.openForMonsters,[oGroup.monsterIDs],oGroup.isInEncyclopedia);
      oMenu.show(_root._xmouse,_root._ymouse);
   }
   function isQuickAction(bRightClick)
   {
      return bRightClick == true || Key.isDown(Key.SHIFT);
   }
   function onSpriteRelease(mcSprite, bRightClick)
   {
      var _loc3_ = mcSprite.data;
      var _loc4_ = _loc3_.id;
      if(this.api.kernel.TutorialManager.isTutorialMode)
      {
         this.api.kernel.TutorialManager.onWaitingCase({code:"SPRITE_RELEASE",params:[_loc3_.id]});
         return undefined;
      }
      if(_loc3_.hasParent)
      {
         this.onSpriteRelease(_loc3_.linkedParent.mc,bRightClick);
         return undefined;
      }
      var _loc0_;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      var _loc9_;
      var _loc10_;
      var _loc11_;
      var _loc12_;
      var _loc13_;
      var _loc14_;
      var _loc15_;
      var _loc16_;
      var _loc17_;
      var _loc19_;
      var _loc20_;
      var _loc21_;
      var _loc22_;
      var _loc23_;
      var _loc24_;
      var _loc25_;
      var _loc26_;
      var _loc27_;
      var _loc28_;
      var _loc29_;
      var _loc30_;
      if((_loc0_ = this.api.datacenter.Game.interactionType) !== 5)
      {
         while(true)
         {
            if(_loc3_ instanceof dofus.datacenter.Mutant && !_loc3_.showIsPlayer)
            {
               if(!this.api.datacenter.Game.isRunning)
               {
                  if(this.api.datacenter.Player.isMutant)
                  {
                     return undefined;
                  }
               }
               _loc5_ = this.mapHandler.getCellData(_loc3_.cellNum).mc;
               this.onCellRelease(_loc5_);
               break;
            }
            if(_loc3_ instanceof dofus.datacenter.Character || _loc3_ instanceof dofus.datacenter.Mutant && _loc3_.showIsPlayer)
            {
               if(this.api.datacenter.Game.isFight)
               {
                  if(this.api.datacenter.Game.isRunning)
                  {
                     _loc6_ = this.mapHandler.getCellData(_loc3_.cellNum).mc;
                     this.onCellRelease(_loc6_);
                     return undefined;
                  }
               }
               if(Key.isDown(Key.CONTROL) && !this.api.datacenter.Player.isAuthorized)
               {
                  this.api.kernel.GameManager.showStackedPlayersMenu(_loc3_.cellNum);
               }
               else
               {
                  this.api.kernel.GameManager.showPlayerPopupMenu(_loc3_,undefined);
               }
               break;
            }
            if(_loc3_ instanceof dofus.datacenter.NonPlayableCharacter)
            {
               if(this.api.datacenter.Player.cantSpeakNPC)
               {
                  return undefined;
               }
               _loc7_ = _loc3_.actions;
               if(this.isQuickAction(bRightClick))
               {
                  var oQuickAction = _loc3_.quickAction;
                  oQuickAction.method.apply(oQuickAction.object,oQuickAction.params);
               }
               else if(_loc7_ != undefined && _loc7_.length != 0)
               {
                  _loc8_ = this.api.ui.createPopupMenu();
                  _loc8_.addStaticItem(_loc3_.name);
                  _loc9_ = _loc7_.length;
                  while(_loc9_-- > 0)
                  {
                     _loc10_ = _loc7_[_loc9_].action;
                     _loc8_.addItem(_loc7_[_loc9_].name,_loc10_.object,_loc10_.method,_loc10_.params);
                  }
                  _loc8_.show(_root._xmouse,_root._ymouse);
               }
               break;
            }
            if(_loc3_ instanceof dofus.datacenter.Team)
            {
               _loc11_ = this.api.datacenter.Player.data.alignment.index;
               _loc12_ = _loc3_.alignment.index;
               _loc13_ = _loc3_.enemyTeam.alignment.index;
               _loc14_ = _loc3_.challenge.fightType;
               _loc15_ = false;
               switch(_loc14_)
               {
                  case 0:
                     switch(_loc3_.type)
                     {
                        case 0:
                        case 2:
                           _loc15_ = this.api.datacenter.Player.canChallenge && (!this.api.datacenter.Player.isMutant || this.api.datacenter.Player.canAttackDungeonMonstersWhenMutant);
                     }
                     break;
                  case 1:
                  case 2:
                     switch(_loc3_.type)
                     {
                        case 0:
                        case 1:
                           if(_loc11_ == _loc12_)
                           {
                              _loc15_ = !this.api.datacenter.Player.isMutant;
                           }
                           else
                           {
                              _loc15_ = this.api.lang.getAlignmentCanJoin(_loc11_,_loc12_) && (this.api.lang.getAlignmentCanAttack(_loc11_,_loc13_) && !this.api.datacenter.Player.isMutant);
                           }
                     }
                     break;
                  case 3:
                     switch(_loc3_.type)
                     {
                        case 0:
                           _loc15_ = !this.api.datacenter.Player.isMutant || this.api.datacenter.Player.canAttackDungeonMonstersWhenMutant;
                           break;
                        case 1:
                           _loc15_ = false;
                     }
                     break;
                  case 4:
                     switch(_loc3_.type)
                     {
                        case 0:
                           _loc15_ = !this.api.datacenter.Player.isMutant || this.api.datacenter.Player.canAttackDungeonMonstersWhenMutant;
                           break;
                        case 1:
                           _loc15_ = false;
                     }
                     break;
                  case 5:
                     switch(_loc3_.type)
                     {
                        case 0:
                           _loc15_ = !this.api.datacenter.Player.isMutant && !this.api.datacenter.Player.cantInteractWithTaxCollector;
                           break;
                        case 3:
                           _loc15_ = false;
                     }
                     break;
                  case 6:
                     switch(_loc3_.type)
                     {
                        case 0:
                           _loc15_ = !this.api.datacenter.Player.isMutant || this.api.datacenter.Player.canAttackDungeonMonstersWhenMutant;
                           break;
                        case 2:
                           _loc15_ = this.api.datacenter.Player.isMutant && !this.api.datacenter.Player.canAttackDungeonMonstersWhenMutant == true;
                     }
               }
               if(_loc15_)
               {
                  _loc17_ = this.api.lang.getMapMaxTeam(this.api.datacenter.Map.id);
                  _loc18_ = this.api.lang.getMapMaxChallenge(this.api.datacenter.Map.id);
                  if(this.isQuickAction(bRightClick) && (_loc3_.challenge.count < _loc18_ && _loc3_.count < _loc17_))
                  {
                     this.api.network.GameActions.joinChallenge(_loc3_.challenge.id,_loc3_.id);
                     this.api.ui.hideTooltip();
                     return undefined;
                  }
                  _loc16_ = this.api.ui.createPopupMenu();
                  _loc16_.addStaticItem(this.api.lang.getText("FIGHT"));
                  if(_loc3_.challenge.count >= _loc18_)
                  {
                     _loc16_.addItem(this.api.lang.getText("JOIN_SMALL") + " (" + this.api.lang.getText("CHALENGE_FULL") + ")",undefined,undefined,undefined,false);
                  }
                  else if(_loc3_.count >= _loc17_)
                  {
                     _loc16_.addItem(this.api.lang.getText("JOIN_SMALL") + " (" + this.api.lang.getText("TEAM_FULL") + ")",undefined,undefined,undefined,false);
                  }
                  else
                  {
                     _loc16_.addItem(this.api.lang.getText("JOIN_SMALL"),this.api.network.GameActions,this.api.network.GameActions.joinChallenge,[_loc3_.challenge.id,_loc3_.id]);
                  }
                  _loc16_.show(_root._xmouse,_root._ymouse);
               }
               break;
            }
            if(_loc3_ instanceof dofus.datacenter.ParkMount)
            {
               if(_loc3_.ownerName == this.api.datacenter.Player.Name || this.api.datacenter.Map.mountPark.guildName == this.api.datacenter.Player.guildInfos.name && this.api.datacenter.Player.guildInfos.playerRights.canManageOtherMount)
               {
                  if(this.isQuickAction(bRightClick))
                  {
                     this.api.network.Mount.parkMountData(_loc3_.id);
                     return undefined;
                  }
                  _loc19_ = this.api.ui.createPopupMenu();
                  _loc19_.addStaticItem(this.api.lang.getText("MOUNT_OF",[_loc3_.ownerName]));
                  _loc19_.addItem(this.api.lang.getText("VIEW_MOUNT_DETAILS"),this.api.network.Mount,this.api.network.Mount.parkMountData,[_loc3_.id]);
                  _loc19_.show(_root._xmouse,_root._ymouse);
               }
               break;
            }
            if(_loc3_ instanceof dofus.datacenter.Creature)
            {
               _loc20_ = this.mapHandler.getCellData(_loc3_.cellNum).mc;
               this.onCellRelease(_loc20_);
               break;
            }
            if(_loc3_ instanceof dofus.datacenter.MonsterGroup || _loc3_ instanceof dofus.datacenter.Monster)
            {
               if(_loc3_ instanceof dofus.datacenter.Monster && this.api.kernel.GameManager.isInMyTeam(_loc3_))
               {
                  this.api.kernel.GameManager.showMonsterPopupMenu(_loc3_);
               }
               if(!this.api.datacenter.Player.isMutant || (this.api.datacenter.Player.canAttackDungeonMonstersWhenMutant || this.api.datacenter.Player.canAttackMonstersAnywhereWhenMutant))
               {
                  _loc21_ = this.mapHandler.getCellData(_loc3_.cellNum).mc;
                  if(_loc3_ instanceof dofus.datacenter.MonsterGroup && !this.api.datacenter.Game.isFight && !this.isQuickAction(bRightClick))
                  {
                     this.showMonsterGroupMenu(_loc3_,_loc21_);
                  }
                  else
                  {
                     this.onCellRelease(_loc21_);
                  }
               }
               break;
            }
            if(_loc3_ instanceof dofus.datacenter.OfflineCharacter)
            {
               if(!this.api.datacenter.Player.isMutant || this.api.datacenter.Player.canAttackDungeonMonstersWhenMutant)
               {
                  if(!this.api.datacenter.Player.canExchange)
                  {
                     return undefined;
                  }
                  if(this.isQuickAction(bRightClick))
                  {
                     this.api.kernel.GameManager.startExchange(4,_loc3_.id,_loc3_.cellNum);
                     return undefined;
                  }
                  _loc22_ = this.api.ui.createPopupMenu();
                  _loc22_.addStaticItem(this.api.lang.getText("SHOP") + " " + this.api.lang.getText("OF") + " " + _loc3_.name);
                  _loc22_.addItem(this.api.lang.getText("BUY"),this.api.kernel.GameManager,this.api.kernel.GameManager.startExchange,[4,_loc3_.id,_loc3_.cellNum]);
                  if(this.api.datacenter.Player.isAtHome(this.api.datacenter.Map.id))
                  {
                     _loc22_.addItem(this.api.lang.getText("KICKOFF"),this.api.network.Basics,this.api.network.Basics.kick,[_loc3_.cellNum]);
                  }
                  _loc22_.show(_root._xmouse,_root._ymouse);
               }
               break;
            }
            if(_loc3_ instanceof dofus.datacenter.TaxCollector)
            {
               if(!this.api.datacenter.Player.isMutant)
               {
                  if(this.api.datacenter.Player.cantInteractWithTaxCollector)
                  {
                     return undefined;
                  }
                  if(this.api.datacenter.Game.isFight)
                  {
                     _loc23_ = this.mapHandler.getCellData(_loc3_.cellNum).mc;
                     this.onCellRelease(_loc23_);
                  }
                  else if(this.isQuickAction(bRightClick))
                  {
                     this.api.network.Dialog.create(_loc4_);
                  }
                  else
                  {
                     _loc24_ = this.api.datacenter.Player.guildInfos.playerRights;
                     _loc25_ = _loc3_.guildName == this.api.datacenter.Player.guildInfos.name;
                     _loc26_ = _loc25_ && _loc24_.canHireTaxCollector;
                     _loc27_ = this.api.ui.createPopupMenu();
                     _loc27_.addStaticItem(_loc3_.name);
                     _loc27_.addItem(this.api.lang.getText("SPEAK"),this.api.network.Dialog,this.api.network.Dialog.create,[_loc4_]);
                     _loc27_.addItem(this.api.lang.getText("COLLECT_TAX"),this.api.kernel.GameManager,this.api.kernel.GameManager.startExchange,[8,_loc4_],_loc25_);
                     _loc27_.addItem(this.api.lang.getText("ATTACK"),this.api.network.GameActions,this.api.network.GameActions.attackTaxCollector,[[_loc4_]],!_loc25_);
                     _loc27_.addItem(this.api.lang.getText("REMOVE"),this.api.kernel.GameManager,this.api.kernel.GameManager.askRemoveTaxCollector,[[_loc4_]],_loc26_);
                     _loc27_.show(_root._xmouse,_root._ymouse);
                  }
               }
               break;
            }
            if(_loc3_ instanceof dofus.datacenter.PrismSprite)
            {
               if(!this.api.datacenter.Player.isMutant)
               {
                  if(this.api.datacenter.Game.isFight)
                  {
                     _loc28_ = this.mapHandler.getCellData(_loc3_.cellNum).mc;
                     this.onCellRelease(_loc28_);
                     break;
                  }
                  _loc29_ = this.api.datacenter.Player.alignment.compareTo(_loc3_.alignment) == 0;
                  if(_loc29_ && this.isQuickAction(bRightClick))
                  {
                     this.api.network.GameActions.usePrism([_loc4_]);
                     return undefined;
                  }
                  _loc30_ = this.api.ui.createPopupMenu();
                  _loc30_.addStaticItem(_loc3_.name);
                  _loc30_.addItem(this.api.lang.getText("USE_WORD"),this.api.network.GameActions,this.api.network.GameActions.usePrism,[[_loc4_]],_loc29_);
                  _loc30_.addItem(this.api.lang.getText("ATTACK"),this.api.network.GameActions,this.api.network.GameActions.attackPrism,[[_loc4_]],!_loc29_ && this.api.datacenter.Player.alignment.index != 0);
                  _loc30_.show(_root._xmouse,_root._ymouse);
               }
            }
            break;
         }
      }
      else
      {
         if(this.api.datacenter.Player.currentUseObject != null && this.api.datacenter.Basics.gfx_canLaunch == true)
         {
            this.api.network.Items.use(this.api.datacenter.Player.currentUseObject.ID,_loc3_.id,_loc3_.cellNum);
         }
         this.api.gfx.setInteraction(ank.battlefield.Constants.INTERACTION_CELL_RELEASE);
         this.api.gfx.clearPointer();
         this.unSelect(true);
         this.api.datacenter.Player.reset();
         this.api.ui.removeCursor();
         this.api.datacenter.Game.setInteractionType("move");
      }
   }
   function onSpriteRollOver(mcSprite)
   {
      if(this.api.ui.getUIComponent("Zoom") != undefined)
      {
         return undefined;
      }
      var _loc5_ = mcSprite.data;
      var _loc6_ = dofus.Constants.OVERHEAD_TEXT_OTHER;
      if(_loc5_.isClear)
      {
         return undefined;
      }
      if(_loc5_.hasParent)
      {
         this.onSpriteRollOver(_loc5_.linkedParent.mc);
         return undefined;
      }
      var _loc8_;
      if(this.api.datacenter.Game.isRunning || this.api.datacenter.Game.interactionType == 5)
      {
         _loc8_ = this.mapHandler.getCellData(_loc5_.cellNum).mc;
         if(_loc5_.isVisible)
         {
            this.onCellRollOver(_loc8_);
         }
      }
      var _loc9_ = _loc5_.name;
      var _loc10_;
      var _loc3_;
      var _loc11_;
      var _loc4_;
      var _loc7_;
      var _loc12_;
      var _loc13_;
      var _loc14_;
      var _loc15_;
      if(_loc5_ instanceof dofus.datacenter.Mutant && _loc5_.showIsPlayer)
      {
         if(this.api.datacenter.Game.isRunning)
         {
            _loc9_ = _loc5_.playerName + " (" + _loc5_.LP + ")";
            this.showSpriteInfosIfWeNeed(_loc5_);
         }
         else
         {
            _loc9_ = _loc5_.playerName + " [" + _loc5_.monsterName + " (" + _loc5_.Level + ")]";
         }
      }
      else if(_loc5_ instanceof dofus.datacenter.Mutant || (_loc5_ instanceof dofus.datacenter.Creature || _loc5_ instanceof dofus.datacenter.Monster))
      {
         _loc6_ = dofus.Constants.NPC_ALIGNMENT_COLOR[_loc5_.alignment.index];
         if(this.api.datacenter.Game.isRunning)
         {
            _loc9_ += " (" + _loc5_.LP + ")";
            this.showSpriteInfosIfWeNeed(_loc5_);
         }
         else
         {
            _loc9_ += " (" + _loc5_.Level + ")";
         }
      }
      else if(_loc5_ instanceof dofus.datacenter.Character)
      {
         _loc6_ = dofus.Constants.OVERHEAD_TEXT_CHARACTER;
         if(this.api.datacenter.Game.isRunning)
         {
            _loc9_ += " (" + _loc5_.LP + ")";
            if(_loc5_.isVisible)
            {
               _loc10_ = _loc5_.EffectsManager.getEffects();
               if(_loc10_.length != 0)
               {
                  this.addSpriteOverHeadItem(_loc5_.id,"effects",dofus.graphics.battlefield.EffectsOverHead,[_loc10_]);
               }
            }
            this.showSpriteInfosIfWeNeed(_loc5_);
         }
         else if(this.api.datacenter.Game.isFight)
         {
            _loc9_ += " (" + _loc5_.Level + ")";
         }
         if(!_loc5_.isVisible)
         {
            return undefined;
         }
         _loc3_ = dofus.Constants.DEMON_ANGEL_FILE;
         if(_loc5_.alignment.fallenAngelDemon)
         {
            _loc3_ = dofus.Constants.FALLEN_DEMON_ANGEL_FILE;
         }
         _loc11_ = !_loc5_.haveFakeAlignement ? _loc5_.alignment.index : _loc5_.fakeAlignment.index;
         if(_loc5_.rank.value > 0)
         {
            if(_loc11_ == 1)
            {
               _loc4_ = _loc5_.rank.value;
            }
            else if(_loc11_ == 2)
            {
               _loc4_ = 10 + _loc5_.rank.value;
            }
            else if(_loc11_ == 3)
            {
               _loc4_ = 20 + _loc5_.rank.value;
            }
         }
         _loc7_ = _loc5_.title;
         if(_loc5_.guildName != undefined && _loc5_.guildName.length != 0)
         {
            _loc9_ = "";
            this.addSpriteOverHeadItem(_loc5_.id,"text",dofus.graphics.battlefield.GuildOverHead,[_loc5_.guildName,_loc5_.name,_loc5_.emblem,_loc3_,_loc4_,_loc5_.pvpGain,_loc7_],undefined,true);
         }
      }
      else if(_loc5_ instanceof dofus.datacenter.TaxCollector)
      {
         if(this.api.datacenter.Game.isRunning)
         {
            _loc9_ += " (" + _loc5_.LP + ")";
            this.showSpriteInfosIfWeNeed(_loc5_);
         }
         else if(this.api.datacenter.Game.isFight)
         {
            _loc9_ += " (" + _loc5_.Level + ")";
         }
         else
         {
            _loc9_ = "";
            this.addSpriteOverHeadItem(_loc5_.id,"text",dofus.graphics.battlefield.GuildOverHead,[_loc5_.guildName,_loc5_.name,_loc5_.emblem]);
         }
      }
      else if(_loc5_ instanceof dofus.datacenter.PrismSprite)
      {
         _loc3_ = dofus.Constants.DEMON_ANGEL_FILE;
         if(_loc5_.alignment.value > 0)
         {
            if(_loc5_.alignment.index == 1)
            {
               _loc4_ = _loc5_.alignment.value;
            }
            else if(_loc5_.alignment.index == 2)
            {
               _loc4_ = 10 + _loc5_.alignment.value;
            }
            else if(_loc5_.alignment.index == 3)
            {
               _loc4_ = 20 + _loc5_.alignment.value;
            }
         }
         _loc6_ = dofus.Constants.NPC_ALIGNMENT_COLOR[_loc5_.alignment.index];
         this.addSpriteOverHeadItem(_loc5_.id,"text",dofus.graphics.battlefield.TextOverHead,[_loc9_,_loc3_,_loc6_,_loc4_]);
      }
      else if(_loc5_ instanceof dofus.datacenter.ParkMount)
      {
         _loc6_ = dofus.Constants.OVERHEAD_TEXT_CHARACTER;
         _loc9_ = this.api.lang.getText("MOUNT_PARK_OVERHEAD",[_loc5_.modelName,_loc5_.level,_loc5_.ownerName]);
         this.addSpriteOverHeadItem(_loc5_.id,"text",dofus.graphics.battlefield.TextOverHead,[_loc9_,_loc3_,_loc6_,_loc4_]);
      }
      else if(_loc5_ instanceof dofus.datacenter.OfflineCharacter)
      {
         _loc6_ = dofus.Constants.OVERHEAD_TEXT_CHARACTER;
         _loc9_ = "";
         this.addSpriteOverHeadItem(_loc5_.id,"text",dofus.graphics.battlefield.OfflineOverHead,[_loc5_]);
      }
      else if(_loc5_ instanceof dofus.datacenter.NonPlayableCharacter)
      {
         _loc12_ = this.api.datacenter.Map;
         _loc13_ = this.api.datacenter.Subareas.getItemAt(_loc12_.subarea);
         if(_loc13_ != undefined)
         {
            _loc6_ = dofus.Constants.NPC_ALIGNMENT_COLOR[_loc13_.alignment.index];
         }
      }
      else if(_loc5_ instanceof dofus.datacenter.MonsterGroup || _loc5_ instanceof dofus.datacenter.Team)
      {
         if(_loc5_.alignment.index != -1)
         {
            _loc6_ = dofus.Constants.NPC_ALIGNMENT_COLOR[_loc5_.alignment.index];
         }
         _loc14_ = _loc5_.challenge.fightType;
         if(_loc5_.isVisible && (_loc5_ instanceof dofus.datacenter.MonsterGroup || _loc5_.type == 1 && (_loc14_ == 2 || (_loc14_ == 3 || _loc14_ == 4))))
         {
            if(_loc9_ != "")
            {
               _loc15_ = dofus.Constants.OVERHEAD_TEXT_TITLE;
               this.addSpriteOverHeadItem(_loc5_.id,"text",dofus.graphics.battlefield.TextWithTitleOverHead,[_loc9_,_loc3_,_loc6_,_loc4_,this.api.lang.getText("LEVEL") + " " + _loc5_.totalLevel,_loc15_,_loc5_.bonusValue]);
            }
            this.selectSprite(_loc5_.id,true);
            return undefined;
         }
      }
      if(_loc5_.isVisible)
      {
         if(_loc9_ != "")
         {
            this.addSpriteOverHeadItem(_loc5_.id,"text",dofus.graphics.battlefield.TextOverHead,[_loc9_,_loc3_,_loc6_,_loc4_,_loc5_.pvpGain,_loc7_]);
         }
         this.selectSprite(_loc5_.id,true);
      }
   }
   function onSpriteRollOut(mcSprite)
   {
      var _loc3_ = mcSprite.data;
      if(_loc3_.hasParent)
      {
         this.onSpriteRollOut(_loc3_.linkedParent.mc);
         return undefined;
      }
      var _loc4_;
      if(this.api.datacenter.Game.isRunning || this.api.datacenter.Game.interactionType == 5)
      {
         this.hideSpriteInfos();
         _loc4_ = this.mapHandler.getCellData(_loc3_.cellNum).mc;
         this.onCellRollOut(_loc4_);
      }
      this.removeSpriteOverHeadLayer(_loc3_.id,"text");
      this.removeSpriteOverHeadLayer(_loc3_.id,"effects");
      this.selectSprite(_loc3_.id,false);
   }
   function onObjectRelease(mcObject, bRightClick)
   {
      this.api.ui.hideTooltip();
      var _loc3_ = mcObject.cellData;
      var _loc4_ = _loc3_.mc;
      var _loc5_ = _loc3_.layerObject2Num;
      if(this.api.kernel.TutorialManager.isTutorialMode)
      {
         this.api.kernel.TutorialManager.onWaitingCase({code:"OBJECT_RELEASE",params:[_loc3_.num,_loc5_]});
         return undefined;
      }
      var _loc6_ = _loc3_.layerObjectExternalData;
      var _loc7_;
      if(_loc6_ != undefined)
      {
         if(_loc6_.durability != undefined)
         {
            if(this.api.datacenter.Map.mountPark.isMine(this.api))
            {
               _loc7_ = this.api.ui.createPopupMenu();
               _loc7_.addStaticItem(_loc6_.name);
               _loc7_.addItem(this.api.lang.getText("REMOVE"),this.api.network.Mount,this.api.network.Mount.removeObjectInPark,[_loc4_.num]);
               _loc7_.show(_root._xmouse,_root._ymouse);
               return undefined;
            }
         }
      }
      var _loc8_;
      var _loc9_;
      var _loc10_;
      var _loc11_;
      var _loc12_;
      var _loc13_;
      var _loc14_;
      var _loc15_;
      var _loc16_;
      var _loc17_;
      var _loc19_;
      var _loc20_;
      var _loc21_;
      var _loc22_;
      var _loc23_;
      var _loc24_;
      var _loc25_;
      var _loc26_;
      var _loc27_;
      var _loc28_;
      var _loc29_;
      var _loc30_;
      var _loc31_;
      var _loc32_;
      var _loc33_;
      var _loc34_;
      var _loc35_;
      var _loc36_;
      var _loc37_;
      var _loc38_;
      if(!_global.isNaN(_loc5_) && (this.api.datacenter.Player.canUseInteractiveObjects && this.api.datacenter.Game.interactionType != 5))
      {
         _loc8_ = this.api.lang.getInteractiveObjectDataByGfxText(_loc5_);
         _loc9_ = _loc8_.n;
         _loc10_ = _loc8_.sk;
         _loc11_ = _loc8_.t;
         switch(_loc11_)
         {
            case 1:
            case 2:
            case 3:
            case 4:
            case 7:
            case 10:
            case 12:
            case 14:
            case 15:
               _loc12_ = this.api.datacenter.Player.currentJobID != undefined;
               if(_loc12_)
               {
                  _loc13_ = this.api.datacenter.Player.Jobs.findFirstItem("id",this.api.datacenter.Player.currentJobID).item.skills;
               }
               else
               {
                  _loc13_ = new ank.utils.ExtendedArray();
               }
               _loc14_ = this.api.ui.createPopupMenu();
               _loc14_.addStaticItem(_loc9_);
               for(var k in _loc10_)
               {
                  _loc15_ = _loc10_[k];
                  _loc16_ = new dofus.datacenter.Skill(_loc15_);
                  _loc17_ = _loc13_.findFirstItem("id",_loc15_).index != -1;
                  _loc18_ = this.api.datacenter.Player.Level <= dofus.Constants.NOVICE_LEVEL;
                  _loc19_ = _loc16_.getState(_loc17_,false,false,false,false,_loc18_);
                  // Pas de récolte directe (type 1), comme dans Dofus Retro
                  if(_loc19_ == "V" && (_loc11_ != 1 && this.isQuickAction(bRightClick)))
                  {
                     _loc14_.remove();
                     this.api.kernel.GameManager.useRessource(_loc4_,_loc4_.num,_loc15_);
                     return undefined;
                  }
                  if(_loc19_ != "X")
                  {
                     _loc14_.addItem(_loc16_.description,this.api.kernel.GameManager,this.api.kernel.GameManager.useRessource,[_loc4_,_loc4_.num,_loc15_],_loc19_ == "V");
                  }
               }
               _loc14_.show(_root._xmouse,_root._ymouse);
               break;
            case 5:
               _loc20_ = this.api.ui.createPopupMenu();
               _loc21_ = this.api.lang.getHousesDoorText(this.api.datacenter.Map.id,_loc4_.num);
               _loc22_ = this.api.datacenter.Houses.getItemAt(_loc21_);
               _loc20_.addStaticItem(_loc9_ + " " + _loc22_.name);
               if(_loc22_.localOwner)
               {
                  _loc20_.addStaticItem(this.api.lang.getText("MY_HOME"));
               }
               else if(_loc22_.ownerName != undefined)
               {
                  if(_loc22_.ownerName == "?")
                  {
                     _loc20_.addStaticItem(this.api.lang.getText("HOUSE_WITH_NO_OWNER"));
                  }
                  else
                  {
                     _loc20_.addStaticItem(this.api.lang.getText("HOME_OF",[_loc22_.ownerName]));
                  }
               }
               for(var k in _loc10_)
               {
                  _loc23_ = _loc10_[k];
                  _loc24_ = new dofus.datacenter.Skill(_loc23_);
                  _loc25_ = _loc24_.getState(true,_loc22_.localOwner,_loc22_.isForSale,_loc22_.isLocked);
                  if(_loc25_ != "X")
                  {
                     _loc20_.addItem(_loc24_.description,this.api.kernel.GameManager,this.api.kernel.GameManager.useRessource,[_loc4_,_loc4_.num,_loc23_],_loc25_ == "V");
                  }
               }
               _loc20_.show(_root._xmouse,_root._ymouse);
               break;
            case 6:
               _loc26_ = this.api.datacenter.Map.id + "_" + _loc4_.num;
               _loc27_ = this.api.datacenter.Storages.getItemAt(_loc26_);
               _loc28_ = _loc27_.isLocked;
               _loc29_ = this.api.datacenter.Player.isAtHome(this.api.datacenter.Map.id);
               _loc30_ = this.api.ui.createPopupMenu();
               _loc30_.addStaticItem(_loc9_);
               for(var k in _loc10_)
               {
                  _loc31_ = _loc10_[k];
                  _loc32_ = new dofus.datacenter.Skill(_loc31_);
                  _loc33_ = _loc32_.getState(true,_loc29_,true,_loc28_);
                  if(_loc33_ == "V" && ((_loc31_ == SKILL_OPEN_STORAGE || _loc31_ == SKILL_SEARCH_STORAGE) && this.isQuickAction(bRightClick)))
                  {
                     _loc30_.remove();
                     this.api.kernel.GameManager.useRessource(_loc4_,_loc4_.num,_loc31_);
                     return undefined;
                  }
                  if(_loc33_ != "X")
                  {
                     _loc30_.addItem(_loc32_.description,this.api.kernel.GameManager,this.api.kernel.GameManager.useRessource,[_loc4_,_loc4_.num,_loc31_],_loc33_ == "V");
                  }
               }
               _loc30_.show(_root._xmouse,_root._ymouse);
               break;
            case 13:
               _loc34_ = this.api.datacenter.Map.mountPark;
               _loc35_ = this.api.ui.createPopupMenu();
               _loc35_.addStaticItem(_loc9_);
               for(var k in _loc10_)
               {
                  _loc36_ = _loc10_[k];
                  _loc37_ = new dofus.datacenter.Skill(_loc36_);
                  _loc38_ = _loc37_.getState(true,_loc34_.isMine(this.api),_loc34_.price > 0,_loc34_.isPublic || _loc34_.isMine(this.api),false,_loc34_.isPublic);
                  if(_loc38_ != "X")
                  {
                     _loc35_.addItem(_loc37_.description,this.api.kernel.GameManager,this.api.kernel.GameManager.useRessource,[_loc4_,_loc4_.num,_loc36_],_loc38_ == "V");
                  }
               }
               _loc35_.show(_root._xmouse,_root._ymouse);
               break;
            default:
               this.onCellRelease(_loc4_);
         }
      }
      else
      {
         this.onCellRelease(_loc4_);
      }
   }
   function onObjectRollOver(mcObject)
   {
      if(this.api.ui.getUIComponent("Zoom") != undefined)
      {
         return undefined;
      }
      this._mcRollOverObject = mcObject;
      var _loc3_ = mcObject.cellData;
      var _loc4_ = _loc3_.mc;
      var _loc5_ = _loc3_.layerObject2Num;
      if(this.api.datacenter.Game.interactionType == 5)
      {
         _loc4_ = mcObject.cellData.mc;
         this.onCellRollOver(_loc4_);
      }
      mcObject.select(true);
      var _loc6_ = _loc3_.layerObjectExternalData;
      var _loc7_;
      var _loc8_;
      if(_loc6_ != undefined)
      {
         _loc7_ = _loc6_.name;
         if(_loc6_.durability != undefined)
         {
            if(this.api.datacenter.Map.mountPark.isMine(this.api))
            {
               _loc7_ += "\n" + this.api.lang.getText("DURABILITY") + " : " + _loc6_.durability + "/" + _loc6_.durabilityMax;
            }
         }
         _loc8_ = new dofus.datacenter.Character("itemOnCell",ank.battlefield.mc.Sprite,"",_loc4_.num,0,0);
         this.api.datacenter.Sprites.addItemAt("itemOnCell",_loc8_);
         this.api.gfx.addSprite("itemOnCell");
         this.addSpriteOverHeadItem("itemOnCell","text",dofus.graphics.battlefield.TextOverHead,[_loc7_,"",dofus.Constants.OVERHEAD_TEXT_CHARACTER]);
      }
      var _loc9_ = this.api.lang.getInteractiveObjectDataByGfxText(_loc5_);
      var _loc10_ = _loc9_.n;
      var _loc11_ = _loc9_.sk;
      var _loc12_ = _loc9_.t;
      var _loc13_;
      var _loc14_;
      var _loc15_;
      var _loc16_;
      var _loc17_;
      switch(_loc12_)
      {
         case 5:
            _loc13_ = this.api.lang.getHousesDoorText(this.api.datacenter.Map.id,_loc4_.num);
            _loc14_ = dofus.datacenter.House(this.api.datacenter.Houses.getItemAt(_loc13_));
            // Nom de la maison et de son propriétaire au survol de la porte, comme dans Dofus Retro (EMU129-137)
            if(_loc14_ != undefined)
            {
               _loc15_ = new dofus.datacenter.Character("porte",ank.battlefield.mc.Sprite,"",_loc4_.num,0,0);
               this.api.datacenter.Sprites.addItemAt("porte",_loc15_);
               this.api.gfx.addSprite("porte");
               this.addSpriteOverHeadItem("porte","text",dofus.graphics.battlefield.PropertyOverHead,[_loc14_]);
            }
            break;
         case 13:
            _loc16_ = this.api.datacenter.Map.mountPark;
            _loc17_ = new dofus.datacenter.Character("enclos",ank.battlefield.mc.Sprite,"",_loc4_.num,0,0);
            this.api.datacenter.Sprites.addItemAt("enclos",_loc17_);
            this.api.gfx.addSprite("enclos");
            this.addSpriteOverHeadItem("enclos","text",dofus.graphics.battlefield.MountParkOverHead,[_loc16_]);
         default:
            return;
      }
   }
   function onObjectRollOut(mcObject)
   {
      this._mcRollOverObject = undefined;
      this.api.ui.hideTooltip();
      var _loc3_;
      if(this.api.datacenter.Game.interactionType == 5)
      {
         _loc3_ = mcObject.cellData.mc;
         this.onCellRollOut(_loc3_);
      }
      mcObject.select(false);
      this.removeSpriteOverHeadLayer("enclos","text");
      this.removeSprite("enclos",false);
      this.removeSpriteOverHeadLayer("porte","text");
      this.removeSprite("porte",false);
      this.removeSpriteOverHeadLayer("itemOnCell","text");
      this.removeSprite("itemOnCell",false);
   }
   function refreshCreatureMode()
   {
      // Mode créature du Retro (EMU129-137) : une silhouette simple par sorte de combattant, sans monture
      var _loc2_ = this.api.datacenter.Sprites.getItems();
      for(var k in _loc2_)
      {
         this.setSpriteCreatureMode(_loc2_[k],this.api.datacenter.Game.isCreatureMode == true);
      }
   }
   function setSpriteCreatureMode(oSprite, bEnabled)
   {
      if(oSprite == undefined || (oSprite.isClear || oSprite.LP == undefined))
      {
         return undefined;
      }
      if(bEnabled)
      {
         if(oSprite.creatureModeFile == undefined)
         {
            oSprite.creatureModeFile = this.getCreatureFile(oSprite);
            oSprite.normalGfxFile = oSprite.gfxFile;
            oSprite.normalMount = oSprite.mount;
            oSprite.mount = undefined;
            this.setSpriteGfx(oSprite.id,oSprite.creatureModeFile);
         }
         return undefined;
      }
      if(oSprite.creatureModeFile == undefined)
      {
         return undefined;
      }
      oSprite.mount = oSprite.normalMount;
      // Un sort a pu changer son apparence entre-temps : elle est gardée
      if(oSprite.gfxFile == oSprite.creatureModeFile)
      {
         this.setSpriteGfx(oSprite.id,oSprite.normalGfxFile);
      }
      delete oSprite.creatureModeFile;
      delete oSprite.normalGfxFile;
      delete oSprite.normalMount;
   }
   function getCreatureFile(oSprite)
   {
      var _loc3_ = CREATURE_GFX;
      if(oSprite instanceof dofus.datacenter.Character)
      {
         _loc3_ = oSprite.Guild + "2";
      }
      else if(oSprite instanceof dofus.datacenter.TaxCollector || (oSprite instanceof dofus.datacenter.PrismSprite || this.api.lang.getMonstersText(oSprite._nNameID).d))
      {
         _loc3_ = BOSS_CREATURE_GFX;
      }
      else if(oSprite.gfxID == CAWOTTE_GFX)
      {
         _loc3_ = CAWOTTE_CREATURE_GFX;
      }
      else if(oSprite.gfxID == TREE_GFX)
      {
         _loc3_ = TREE_CREATURE_GFX;
      }
      else if(oSprite.isSummoned)
      {
         _loc3_ = oSprite.Team != this.api.datacenter.Player.data.Team ? ENEMY_SUMMON_CREATURE_GFX : ALLIED_SUMMON_CREATURE_GFX;
      }
      return dofus.Constants.CLIPS_PERSOS_PATH + _loc3_ + ".swf";
   }
   function showSpectatedFighter()
   {
      // Le spectateur voit la fiche de celui qui joue, sauf quand il en survole un autre, comme dans le Retro
      var _loc2_ = this.api.datacenter.Sprites.getItemAt(this.api.datacenter.Game.currentPlayerID);
      if(this.api.datacenter.Game.isSpectator && (this._sTimelineItemID == undefined && (_loc2_ != undefined && this.api.kernel.OptionsManager.getOption("SpriteInfos"))))
      {
         this.api.ui.getUIComponent("Banner").showRightPanel("FightSpriteInfos",{data:_loc2_},true);
      }
   }
   function showSpriteInfosIfWeNeed(oSprite)
   {
      // Le combattant survolé ressort aussi dans l'ordre de jeu, comme dans Dofus Retro (EMU129-137)
      this._sTimelineItemID = oSprite.id;
      this.api.ui.getUIComponent("Timeline").itemOver(oSprite.id);
      if(this.api.ui.isCursorHidden())
      {
         if(this.api.kernel.OptionsManager.getOption("SpriteInfos"))
         {
            if(this.api.kernel.OptionsManager.getOption("SpriteMove") && oSprite.isVisible)
            {
               this.api.gfx.drawZone(oSprite.cellNum,0,oSprite.MP,"move",dofus.Constants.CELL_MOVE_RANGE_COLOR,"C");
            }
            this.api.ui.getUIComponent("Banner").showRightPanel("FightSpriteInfos",{data:oSprite});
         }
      }
   }
   function hideSpriteInfos()
   {
      this.api.ui.getUIComponent("Timeline").itemOut(this._sTimelineItemID);
      this._sTimelineItemID = undefined;
      this.api.ui.getUIComponent("Banner").hideRightPanel();
      this.showSpectatedFighter();
      this.api.gfx.clearZoneLayer("move");
   }
}
