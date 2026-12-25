class dofus.graphics.gapi.controls.MouseShortcuts extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnTabItems;
   var _btnTabSpells;
   var _ctr1;
   var _ctr2;
   var _ctr3;
   var _ctr4;
   var _ctr5;
   var _ctr6;
   var _ctr7;
   var _ctr8;
   var _ctr9;
   var _ctr10;
   var _ctr11;
   var _ctr12;
   var _ctr13;
   var _ctr14;
   var _ctrCC;
   var _mcRightClick;
   var addToQueue;
   var createEmptyMovieClip;
   var gapi;
   var getNextHighestDepth;
   var setMovieClipTransform;
   static var TAB_SPELLS = "Spells";
   static var TAB_ITEMS = "Items";
   static var CLASS_NAME = "MouseShortcuts";
   static var MAX_CONTAINER = 24;
   // Code du bouton droit de la souris pour Key.isDown
   static var RIGHT_BUTTON = 2;
   // Onglet S2 de core.swf : ses 14 cases suivent celles de S1
   static var TAB_SPELLS_2 = "Spells2";
   static var SPELLS_2_OFFSET = 14;
   static var MAX_SPELL_POSITION = 28;
   // Méthodes que core.swf redéfinit au chargement, remises par installHandlers
   static var HANDLERS = ["click","dblClick","over","drag","drop"];
   static var NO_TRANSFORM = {ra:100,rb:0,ga:100,gb:0,ba:100,bb:0};
   static var INACTIVE_TRANSFORM = {ra:50,rb:0,ga:50,gb:0,ba:50,bb:0};
   static var WRONG_STATE_TRANSFORM = {ra:50,rb:0,ga:50,gb:0,ba:70,bb:0};
   var _sCurrentTab = "Items";
   function MouseShortcuts()
   {
      super();
   }
   // core.swf remplace ces méthodes par les siennes, qui ne connaissent ni l'échange de deux sorts, ni les raccourcis
   // d'objets. Elles sont donc écrites ici sous un autre nom (emuDrop pour drop), et reprises après son chargement.
   // DofusCore l'appelle avant de créer la barre.
   static function installHandlers()
   {
      var oPrototype = dofus.graphics.gapi.controls.MouseShortcuts.prototype;
      var i = 0;
      while(i < HANDLERS.length)
      {
         var sName = HANDLERS[i];
         oPrototype[sName] = oPrototype["emu" + sName.charAt(0).toUpperCase() + sName.substr(1)];
         i = i + 1;
      }
   }
   function get currentTab()
   {
      return this._sCurrentTab;
   }
   function set meleeVisible(b)
   {
      this._ctrCC._visible = b;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      // La zone du bouton « Obj. », plus large que son dessin, recouvre la moitié de la dernière colonne : elle passe
      // sous les cases, en échangeant sa place avec la plus basse
      this._btnTabItems.swapDepths(this._ctr7);
      this.addToQueue({object:this,method:this.initData});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.addRightClickListeners});
      this.addToQueue({object:this,method:this.addShortcutListeners});
   }
   function getContainer(nID)
   {
      return this["_ctr" + nID];
   }
   function setContainer(nID, cContainer)
   {
      this["_ctr" + nID] = cContainer;
   }
   function initData()
   {
      this._ctrCC.contentPath = dofus.Constants.SPELLS_ICONS_PATH + "0.swf";
   }
   function initTexts()
   {
      this._btnTabSpells.label = this.api.lang.getText("BANNER_TAB_SPELLS");
      this._btnTabItems.label = this.api.lang.getText("BANNER_TAB_ITEMS");
   }
   function addListeners()
   {
      this._btnTabSpells.addEventListener("click",this);
      this._btnTabItems.addEventListener("click",this);
      this._btnTabSpells.addEventListener("over",this);
      this._btnTabItems.addEventListener("over",this);
      this._btnTabSpells.addEventListener("out",this);
      this._btnTabItems.addEventListener("out",this);
      var _loc2_ = 1;
      var _loc3_;
      while(_loc2_ < MAX_CONTAINER)
      {
         _loc3_ = this["_ctr" + _loc2_];
         _loc3_.addEventListener("click",this);
         _loc3_.addEventListener("dblClick",this);
         _loc3_.addEventListener("over",this);
         _loc3_.addEventListener("out",this);
         _loc3_.addEventListener("drag",this);
         _loc3_.addEventListener("drop",this);
         _loc3_.params = {position:_loc2_};
         _loc2_ = _loc2_ + 1;
      }
      this._ctrCC.addEventListener("click",this);
      this._ctrCC.addEventListener("over",this);
      this._ctrCC.addEventListener("out",this);
      this.api.kernel.KeyManager.addShortcutsListener("onShortcut",this);
      this.api.datacenter.Player.Spells.addEventListener("modelChanged",this);
      this.api.datacenter.Player.Inventory.addEventListener("modelChanged",this);
   }
   function clearSpellStateOnAllContainers()
   {
      var _loc2_ = this.api.datacenter.Player.Spells;
      var _loc3_;
      for(var k in _loc2_)
      {
         if(!_global.isNaN(_loc2_[k].position))
         {
            _loc3_ = this["_ctr" + _loc2_[k].position];
            _loc3_.showLabel = false;
            this.setMovieClipTransform(_loc3_.content,NO_TRANSFORM);
         }
      }
      this.setMovieClipTransform(this._ctrCC.content,NO_TRANSFORM);
   }
   function setSpellStateOnAllContainers()
   {
      if(this._sCurrentTab != "Spells")
      {
         return undefined;
      }
      var _loc2_ = this.api.datacenter.Player.Spells;
      for(var k in _loc2_)
      {
         if(!_global.isNaN(_loc2_[k].position))
         {
            this.setSpellStateOnContainer(_loc2_[k].position);
         }
      }
      this.setSpellStateOnContainer(0);
   }
   function setItemStateOnAllContainers()
   {
      if(this._sCurrentTab != TAB_ITEMS)
      {
         return undefined;
      }
      var i = 1;
      while(i < MAX_CONTAINER)
      {
         this.setItemStateOnContainer(i);
         i = i + 1;
      }
   }
   function addShortcutListeners()
   {
      var ref = this;
      var oListener = new Object();
      oListener.modelChanged = function()
      {
         if(ref._sCurrentTab == dofus.graphics.gapi.controls.MouseShortcuts.TAB_ITEMS)
         {
            ref.updateItems();
         }
      };
      this.api.datacenter.Player.InventoryShortcuts.addEventListener("modelChanged",oListener);
   }
   function updateSpells()
   {
      var _loc2_ = new Array();
      var _loc3_ = 1;
      while(_loc3_ < MAX_CONTAINER)
      {
         _loc2_[_loc3_] = true;
         _loc3_ = _loc3_ + 1;
      }
      var _loc4_ = this.api.datacenter.Player.Spells;
      var _loc5_;
      var _loc6_;
      for(var k in _loc4_)
      {
         _loc5_ = _loc4_[k];
         _loc6_ = _loc5_.position;
         if(!_global.isNaN(_loc6_))
         {
            this["_ctr" + _loc6_].contentData = _loc5_;
            _loc2_[_loc6_] = false;
         }
      }
      var _loc7_ = 1;
      while(_loc7_ < MAX_CONTAINER)
      {
         if(_loc2_[_loc7_])
         {
            this["_ctr" + _loc7_].contentData = undefined;
         }
         _loc7_ = _loc7_ + 1;
      }
      this.addToQueue({object:this,method:this.setSpellStateOnAllContainers});
   }
   function updateItems()
   {
      var oShortcuts = this.api.datacenter.Player.InventoryShortcuts;
      var i = 1;
      while(i < MAX_CONTAINER)
      {
         this["_ctr" + i].contentData = oShortcuts.getItemAt(i);
         i = i + 1;
      }
      this.addToQueue({object:this,method:this.setItemStateOnAllContainers});
   }
   function setSpellStateOnContainer(nIndex)
   {
      var _loc3_ = nIndex != 0 ? this["_ctr" + nIndex] : this._ctrCC;
      var _loc4_ = nIndex != 0 ? _loc3_.contentData : this.api.datacenter.Player.Spells[0];
      if(_loc4_ == undefined)
      {
         return undefined;
      }
      var _loc5_;
      if(this.api.kernel.TutorialManager.isTutorialMode)
      {
         _loc5_.can = true;
      }
      else
      {
         _loc5_ = this.api.datacenter.Player.SpellsManager.checkCanLaunchSpellReturnObject(_loc4_.ID);
      }
      if(_loc5_.can == false)
      {
         switch(_loc5_.type)
         {
            case "NOT_IN_REQUIRED_STATE":
            case "IN_FORBIDDEN_STATE":
               this.setMovieClipTransform(_loc3_.content,WRONG_STATE_TRANSFORM);
               if(_loc5_.params[1])
               {
                  _loc3_.showLabel = true;
                  _loc3_.label = _loc5_.params[1];
               }
               else
               {
                  _loc3_.showLabel = false;
               }
               break;
            case "NOT_ENOUGH_AP":
            case "CANT_SUMMON_MORE_CREATURE":
            case "CANT_LAUNCH_MORE":
            case "CANT_RELAUNCH":
            case "NOT_IN_FIGHT":
               _loc3_.showLabel = false;
               this.setMovieClipTransform(_loc3_.content,INACTIVE_TRANSFORM);
               break;
            case "CANT_LAUNCH_BEFORE":
               this.setMovieClipTransform(_loc3_.content,INACTIVE_TRANSFORM);
               _loc3_.showLabel = true;
               _loc3_.label = _loc5_.params[0];
         }
      }
      else
      {
         _loc3_.showLabel = false;
         this.setMovieClipTransform(_loc3_.content,NO_TRANSFORM);
      }
   }
   function setItemStateOnContainer(nIndex)
   {
      var _loc3_ = this["_ctr" + nIndex];
      var _loc4_ = _loc3_.contentData;
      if(_loc4_ == undefined)
      {
         return undefined;
      }
      _loc3_.showLabel = _loc4_.label.length > 0;
      if(this.api.datacenter.Game.isRunning || !_loc4_.isOwned)
      {
         this.setMovieClipTransform(_loc3_.content,INACTIVE_TRANSFORM);
      }
      else
      {
         this.setMovieClipTransform(_loc3_.content,NO_TRANSFORM);
      }
   }
   function updateCurrentTabInformations()
   {
      switch(this._sCurrentTab)
      {
         case "Spells":
            this.updateSpells();
            this._ctrCC._visible = !this.api.datacenter.Player.isMutant;
            break;
         case "Items":
            this.updateItems();
            this._ctrCC._visible = false;
            this.api.ui.getUIComponent("Banner").updateEye();
         default:
            return;
      }
   }
   function setCurrentTab(sNewTab)
   {
      var _loc3_;
      var _loc4_;
      if(sNewTab != this._sCurrentTab)
      {
         _loc3_ = this["_btnTab" + this._sCurrentTab];
         _loc4_ = this["_btnTab" + sNewTab];
         _loc3_.selected = true;
         _loc3_.enabled = true;
         _loc4_.selected = false;
         _loc4_.enabled = false;
         this._sCurrentTab = sNewTab;
         this.updateCurrentTabInformations();
      }
   }
   function onShortcut(sShortcut)
   {
      var _loc3_ = true;
      switch(sShortcut)
      {
         case "SWAP":
            this.setCurrentTab(this._sCurrentTab != "Spells" ? "Spells" : "Items");
            _loc3_ = false;
            break;
         case "SH0":
            this.click({target:this._ctrCC});
            _loc3_ = false;
            break;
         case "SH1":
            this.click({target:this._ctr1,keyBoard:true});
            _loc3_ = false;
            break;
         case "SH2":
            this.click({target:this._ctr2,keyBoard:true});
            _loc3_ = false;
            break;
         case "SH3":
            this.click({target:this._ctr3,keyBoard:true});
            _loc3_ = false;
            break;
         case "SH4":
            this.click({target:this._ctr4,keyBoard:true});
            _loc3_ = false;
            break;
         case "SH5":
            this.click({target:this._ctr5,keyBoard:true});
            _loc3_ = false;
            break;
         case "SH6":
            this.click({target:this._ctr6,keyBoard:true});
            _loc3_ = false;
            break;
         case "SH7":
            this.click({target:this._ctr7,keyBoard:true});
            _loc3_ = false;
            break;
         case "SH8":
            this.click({target:this._ctr8,keyBoard:true});
            _loc3_ = false;
            break;
         case "SH9":
            this.click({target:this._ctr9,keyBoard:true});
            _loc3_ = false;
            break;
         case "SH10":
            this.click({target:this._ctr10,keyBoard:true});
            _loc3_ = false;
            break;
         case "SH11":
            this.click({target:this._ctr11,keyBoard:true});
            _loc3_ = false;
            break;
         case "SH12":
            this.click({target:this._ctr12,keyBoard:true});
            _loc3_ = false;
            break;
         case "SH13":
            this.click({target:this._ctr13,keyBoard:true});
            _loc3_ = false;
            break;
         case "SH14":
            this.click({target:this._ctr14,keyBoard:true});
            _loc3_ = false;
      }
      return _loc3_;
   }
   function emuClick(oEvent)
   {
      var _loc3_;
      var _loc4_;
      var _loc5_;
      switch(oEvent.target._name)
      {
         case "_btnTabSpells":
            this.api.sounds.events.onBannerSpellItemButtonClick();
            this.setCurrentTab("Spells");
            return;
         case "_btnTabSpells2":
            this.api.sounds.events.onBannerSpellItemButtonClick();
            this.setCurrentTab(TAB_SPELLS_2);
            return;
         case "_btnTabItems":
            this.api.sounds.events.onBannerSpellItemButtonClick();
            this.setCurrentTab("Items");
            return;
         case "_ctrCC":
            if(this._ctrCC._visible)
            {
               if(this.api.kernel.TutorialManager.isTutorialMode)
               {
                  this.api.kernel.TutorialManager.onWaitingCase({code:"CC_CONTAINER_SELECT"});
                  return;
               }
               this.api.kernel.GameManager.switchToSpellLaunch(this.api.datacenter.Player.Spells[0],false);
            }
            return;
         default:
            switch(this._sCurrentTab)
            {
               case "Spells":
               case "Spells2":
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
                  _loc3_ = oEvent.target.contentData;
                  if(_loc3_ == undefined)
                  {
                     return undefined;
                  }
                  this.api.kernel.GameManager.switchToSpellLaunch(_loc3_,true);
                  break;
               case "Items":
                  if(this.api.kernel.TutorialManager.isTutorialMode)
                  {
                     this.api.kernel.TutorialManager.onWaitingCase({code:"OBJECT_CONTAINER_SELECT",params:[Number(oEvent.target._name.substr(4))]});
                     break;
                  }
                  _loc5_ = oEvent.target.contentData;
                  if(_loc5_ == undefined)
                  {
                     return undefined;
                  }
                  if(Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY) && _loc5_.isOwned)
                  {
                     this.api.kernel.GameManager.insertItemInChat(_loc5_.item);
                     return undefined;
                  }
                  _loc4_ = this.gapi.getUIComponent("Inventory");
                  if(_loc4_ != undefined)
                  {
                     _loc4_.showItemInfos(_loc5_.item);
                  }
                  else if(oEvent.keyBoard)
                  {
                     this.useItemShortcut(_loc5_);
                  }
                  else if(_loc5_.canTarget && this.api.datacenter.Player.canUseObject)
                  {
                     this.api.kernel.GameManager.switchToItemTarget(_loc5_.item);
                  }
            }
            return;
      }
   }
   function emuDblClick(oEvent)
   {
      var _loc0_;
      var _loc3_;
      switch(this._sCurrentTab)
      {
         case "Spells":
         case "Spells2":
            if((_loc0_ = oEvent.target._name) !== "_ctrCC")
            {
               _loc3_ = oEvent.target.contentData;
            }
            else
            {
               _loc3_ = this.api.datacenter.Player.Spells[0];
            }
            if(_loc3_ == undefined)
            {
               return undefined;
            }
            this.gapi.loadUIAutoHideComponent("SpellInfos","SpellInfos",{spell:_loc3_},{bStayIfPresent:true});
            break;
         case "Items":
            this.useItemShortcut(oEvent.target.contentData);
         default:
            return;
      }
   }
   // Touche ou double-clic : déséquiper, équiper, utiliser ou cibler, dans cet ordre (Dofus Retro). Une ressource
   // n'a pas d'action.
   function useItemShortcut(oShortcut)
   {
      if(!oShortcut.isOwned)
      {
         return undefined;
      }
      var oItem = oShortcut.item;
      if(oShortcut.isEquipped)
      {
         this.api.network.Items.movement(oItem.ID,-1);
      }
      else if(this.canEquip(oItem))
      {
         this.equipItem(oItem);
      }
      else if(this.api.datacenter.Player.canUseObject)
      {
         if(oItem.canUse)
         {
            this.api.network.Items.use(oItem.ID);
         }
         else if(oItem.canTarget)
         {
            this.api.kernel.GameManager.switchToItemTarget(oItem);
         }
      }
   }
   function canEquip(oItem)
   {
      var aNotEquipable = dofus.graphics.gapi.ui.Inventory.SUPERTYPE_NOT_EQUIPABLE;
      var i = 0;
      while(i < aNotEquipable.length)
      {
         if(aNotEquipable[i] == oItem.superType)
         {
            return false;
         }
         i = i + 1;
      }
      return this.api.lang.getSlotsFromSuperType(oItem.superType).length > 0;
   }
   // Première place libre, sinon celle changée il y a le plus longtemps, comme Inventory.equipItem, qui a besoin
   // de l'inventaire ouvert.
   function equipItem(oItem)
   {
      var aSlots = this.api.lang.getSlotsFromSuperType(oItem.superType);
      var aInventory = this.api.datacenter.Player.Inventory;
      var nOldest = getTimer();
      var nSlot = aSlots[0];
      var oReplaced = aInventory.findFirstItem("position",nSlot).item;
      var i = 0;
      while(i < aSlots.length)
      {
         var oWorn = aInventory.findFirstItem("position",aSlots[i]).item;
         if(oWorn == undefined)
         {
            nSlot = aSlots[i];
            oReplaced = undefined;
            break;
         }
         var nModified = this.api.kernel.GameManager.getLastModified(aSlots[i]);
         if(nModified < nOldest)
         {
            nOldest = nModified;
            nSlot = aSlots[i];
            oReplaced = oWorn;
         }
         i = i + 1;
      }
      if(oItem.superType == 12 && (!this.api.datacenter.Game.isFight && this.api.datacenter.Player.isRiding))
      {
         // Un familier ne se porte pas sur une monture
         this.api.network.Mount.ride();
      }
      if(oReplaced != undefined)
      {
         this.api.network.Items.movement(oReplaced.ID,-1);
      }
      this.api.network.Items.movement(oItem.ID,nSlot);
   }
   function emuOver(oEvent)
   {
      if(!this.gapi.isCursorHidden())
      {
         return undefined;
      }
      var _loc0_;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      var _loc3_;
      var _loc4_;
      if((_loc0_ = oEvent.target._name) !== "_ctrCC")
      {
         switch(this._sCurrentTab)
         {
            case "Spells":
            case "Spells2":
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
                     if(_loc6_.isOwned && this.canEquip(_loc6_.item))
                     {
                        _loc7_ += "\n" + this.api.lang.getText(_loc6_.isEquipped ? "HELP_SHORTCUT_DBLCLICK_UNEQUIP" : "HELP_SHORTCUT_DBLCLICK_EQUIP");
                     }
                     else if(_loc6_.canUse && _loc6_.canTarget)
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
      }
      else
      {
         _loc3_ = this.api.datacenter.Player.Spells[0];
         _loc4_ = this.api.kernel.GameManager.getCriticalHitChance(this.api.datacenter.Player.weaponItem.criticalHit);
         this.gapi.showTooltip(_loc3_.name + "\n" + _loc3_.descriptionVisibleEffects + " (" + _loc3_.apCost + " " + this.api.lang.getText("AP") + (_global.isNaN(_loc4_) ? "" : ", " + this.api.lang.getText("ACTUAL_CRITICAL_CHANCE") + ": 1/" + _loc4_) + ")",oEvent.target,-30,{bXLimit:true,bYLimit:false});
      }
   }
   function addRightClickListeners()
   {
      // core.swf redéfinit addListeners, over et out : le clic droit a donc son propre écouteur
      var ref = this;
      var _loc2_ = new Object();
      _loc2_.over = function(oEvent)
      {
         ref.overSpell(oEvent.target);
      };
      _loc2_.out = function()
      {
         ref._mcRightClick.removeMovieClip();
      };
      var _loc3_ = 1;
      while(_loc3_ < MAX_CONTAINER)
      {
         this["_ctr" + _loc3_].addEventListener("over",_loc2_);
         this["_ctr" + _loc3_].addEventListener("out",_loc2_);
         _loc3_ = _loc3_ + 1;
      }
   }
   function overSpell(ctrSpell)
   {
      var _loc3_ = ctrSpell.contentData;
      if(this._sCurrentTab == TAB_ITEMS || (_loc3_ == undefined || !this.canRightClick(_loc3_)))
      {
         return undefined;
      }
      this.watchRightClick(_loc3_,ctrSpell);
   }
   function canRightClick(oSpell)
   {
      return this.api.datacenter.Game.isRunning && oSpell.rangeMin == 0 && this.api.kernel.OptionsManager.getOption("RightClickToCast");
   }
   function watchRightClick(oSpell, ctrSpell)
   {
      // Clic droit sur un sort : le lancer sur soi, comme dans Dofus Retro (EMU129-61).
      // L'ActionScript 2 n'a pas d'événement pour ce bouton : son état est lu à chaque image pendant le survol.
      var ref = this;
      var wasDown = true;
      var tooltipShown = false;
      this.createEmptyMovieClip("_mcRightClick",this.getNextHighestDepth());
      this._mcRightClick.onEnterFrame = function()
      {
         if(!tooltipShown)
         {
            // Une image plus tard, pour remplacer l'infobulle que « over » vient d'afficher
            tooltipShown = true;
            ref.showRightClickTooltip(oSpell,ctrSpell);
         }
         var _loc2_ = Key.isDown(dofus.graphics.gapi.controls.MouseShortcuts.RIGHT_BUTTON);
         if(_loc2_ && !wasDown)
         {
            ref.castSpellOnSelf(oSpell);
         }
         wasDown = _loc2_;
      };
   }
   function showRightClickTooltip(oSpell, ctrSpell)
   {
      this.gapi.showTooltip(oSpell.name + " (" + oSpell.apCost + " " + this.api.lang.getText("AP") + (oSpell.actualCriticalHit <= 0 ? "" : ", " + this.api.lang.getText("ACTUAL_CRITICAL_CHANCE") + ": 1/" + oSpell.actualCriticalHit) + ")\n" + this.api.lang.getText("RIGHT_CLICK_TO_CAST_SPELL_ON_SELF"),ctrSpell,-35,{bXLimit:true,bYLimit:false});
   }
   function castSpellOnSelf(oSpell)
   {
      var _loc3_ = this.api.datacenter.Player.currentUseObject;
      this.api.datacenter.Player.currentUseObject = null;
      this.api.kernel.GameManager.switchToSpellLaunch(oSpell,true);
      if(this.api.datacenter.Player.currentUseObject != oSpell)
      {
         // Pas possible pour l'instant : switchToSpellLaunch a dit pourquoi
         this.api.datacenter.Player.currentUseObject = _loc3_;
         return undefined;
      }
      this.api.datacenter.Basics.gfx_canLaunch = true;
      this.api.gfx.onCellRelease(this.api.gfx.mapHandler.getCellData(this.api.datacenter.Player.data.cellNum).mc);
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
   function emuDrag(oEvent)
   {
      var _loc3_ = oEvent.target.contentData;
      if(_loc3_ == undefined)
      {
         return undefined;
      }
      switch(this._sCurrentTab)
      {
         case "Spells":
         case "Spells2":
            if(this.gapi.getUIComponent("Spells") == undefined && !Key.isDown(Key.SHIFT))
            {
               return undefined;
            }
            break;
         case "Items":
            if(this.gapi.getUIComponent("Inventory") == undefined && !Key.isDown(Key.SHIFT))
            {
               return undefined;
            }
      }
      this.gapi.removeCursor();
      this.gapi.setCursor(_loc3_);
   }
   function emuDrop(oEvent)
   {
      switch(this._sCurrentTab)
      {
         case "Spells":
            this.dropSpell(oEvent.target.params.position);
            break;
         case "Spells2":
            this.dropSpell(oEvent.target.params.position + SPELLS_2_OFFSET);
            break;
         case "Items":
            this.dropItem(oEvent.target.params.position);
         default:
            return;
      }
   }
   function dropSpell(nPosition)
   {
      if(this.gapi.getUIComponent("Spells") == undefined && !Key.isDown(Key.SHIFT))
      {
         return undefined;
      }
      var oSpell = this.gapi.getCursor();
      if(!(oSpell instanceof dofus.datacenter.Spell) || nPosition > MAX_SPELL_POSITION)
      {
         return undefined;
      }
      this.gapi.removeCursor();
      var nOldPosition = this.getSpellPosition(oSpell);
      if(nOldPosition == nPosition)
      {
         return undefined;
      }
      var oReplaced = this.getSpellAt(nPosition);
      oSpell.position = nPosition;
      this.api.network.Spells.moveToUsed(oSpell.ID,nPosition);
      if(oReplaced != undefined)
      {
         // Le sort déjà sur la case prend la place de celui qu'on déplace, au lieu de quitter la barre.
         // Le serveur le retire de la barre au premier déplacement : le second le remet sur l'ancienne case.
         oReplaced.position = nOldPosition;
         if(nOldPosition != undefined)
         {
            this.api.network.Spells.moveToUsed(oReplaced.ID,nOldPosition);
         }
      }
      this.updateSpells();
   }
   // Case d'un sort, ou undefined s'il n'est pas dans la barre
   function getSpellPosition(oSpell)
   {
      var nPosition = Number(oSpell.position);
      return oSpell.position == undefined || (_global.isNaN(nPosition) || nPosition < 1) ? undefined : nPosition;
   }
   function getSpellAt(nPosition)
   {
      var aSpells = this.api.datacenter.Player.Spells;
      var i = 0;
      while(i < aSpells.length)
      {
         if(this.getSpellPosition(aSpells[i]) == nPosition)
         {
            return aSpells[i];
         }
         i = i + 1;
      }
      return undefined;
   }
   // Le serveur répond par la nouvelle case (Items.onShortcut) : tout objet du sac est accepté, comme dans Retro
   function dropItem(nPosition)
   {
      if(this.gapi.getUIComponent("Inventory") == undefined && !Key.isDown(Key.SHIFT))
      {
         return undefined;
      }
      var oDropped = this.gapi.getCursor();
      if(oDropped.isShortcut)
      {
         this.gapi.removeCursor();
         if(oDropped.position != nPosition)
         {
            this.api.network.Items.moveShortcut(oDropped.position,nPosition);
         }
      }
      else if(oDropped instanceof dofus.datacenter.Item)
      {
         this.gapi.removeCursor();
         this.api.network.Items.addShortcut(nPosition,oDropped.ID);
      }
   }
   function modelChanged(oEvent)
   {
      switch(oEvent.eventName)
      {
         case "updateOne":
         case "updateAll":
      }
      if(oEvent.target == this.api.datacenter.Player.Spells)
      {
         if(this._sCurrentTab != TAB_ITEMS)
         {
            this.updateSpells();
         }
      }
      else if(this._sCurrentTab == "Items")
      {
         this.updateItems();
      }
   }
}
