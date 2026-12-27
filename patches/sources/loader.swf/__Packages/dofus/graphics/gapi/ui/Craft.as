// L'atelier de Dofus Retro (EMU129-143) : recherche, runes et âmes dans le sac, kamas et pods, bulles des objets, séries
// menées par le serveur et que l'on peut arrêter
class dofus.graphics.gapi.ui.Craft extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _aGarbageMemory;
   var _bIsLooping;
   var _bMakeAll;
   var _btnApplyRunes;
   var _btnClose;
   var _btnCraft;
   var _btnMemoryRecall;
   var _btnQuantity;
   var _btnSearch;
   var _btnTries;
   var _btnValidate;
   var _cgDistant;
   var _cgGrid;
   var _cgLocal;
   var _ctrPreview;
   var _cvCraftViewer;
   var _eaDataProvider;
   var _eaDistantDataProvider;
   var _eaLocalDataProvider;
   var _itvItemViewer;
   var _lblNewObject;
   var _lblSkill;
   var _mcArrow;
   var _mcFiligrane;
   var _mcPlacer;
   var _nArrowToLocalWin;
   var _nCgDistantToDistantWin;
   var _nCgLocalWinLocal;
   var _nDistantToLocalWin;
   var _nLblNewToDistantWin;
   var _nLocalWinToCgLocal;
   var _nMaxItem;
   var _nMaxRight;
   var _nSkillId;
   var _oBag;
   var _winCraftViewer;
   var _winDistant;
   var _winInventory;
   var _winItemViewer;
   var _winLocal;
   var addToQueue;
   var api;
   var attachMovie;
   var gapi;
   var getNextHighestDepth;
   var setMovieClipTransform;
   static var CLASS_NAME = "Craft";
   static var GRID_CONTAINER_WIDTH = 38;
   // Le plan de travail est assombri pendant une série
   static var LOCKED_COLOR = {ra:70,rb:0,ga:70,gb:0,ba:70,bb:0};
   static var UNLOCKED_COLOR = {ra:100,rb:0,ga:100,gb:0,ba:100,bb:0};
   var _bInvalidateDistant = false;
   var _nCurrentQuantity = 1;
   function Craft()
   {
      super();
      if(!_global.API.lang.getConfigText("ENABLE_LOOP_CRAFTING"))
      {
         this._btnQuantity._visible = false;
      }
      if(!_global.API.lang.getConfigText("ENABLE_LOOP_CRAFTING_FM"))
      {
         this._btnTries._visible = false;
      }
   }
   function set maxItem(nMaxItem)
   {
      this._nMaxItem = Number(nMaxItem);
   }
   function set skillId(nSkillId)
   {
      this._nSkillId = Number(nSkillId);
      this._btnTries._visible = false;
      this._btnApplyRunes._visible = false;
      if(_global.API.lang.getConfigText("ENABLE_LOOP_CRAFTING"))
      {
         this._btnQuantity._visible = true;
      }
      this._btnCraft._visible = true;
      this._btnMemoryRecall._visible = true;
      this._btnValidate._visible = true;
   }
   function set dataProvider(eaDataProvider)
   {
      this._eaDataProvider.removeEventListener("modelChanged",this);
      this._eaDataProvider = eaDataProvider;
      this._eaDataProvider.addEventListener("modelChanged",this);
      this.modelChanged();
   }
   function set localDataProvider(eaLocalDataProvider)
   {
      this._eaLocalDataProvider.removeEventListener("modelChanged",this);
      this._eaLocalDataProvider = eaLocalDataProvider;
      this._eaLocalDataProvider.addEventListener("modelChanged",this);
      this.modelChanged();
   }
   function set distantDataProvider(eaDistantDataProvider)
   {
      this._eaDistantDataProvider.removeEventListener("modelChanged",this);
      this._eaDistantDataProvider = eaDistantDataProvider;
      this._eaDistantDataProvider.addEventListener("modelChanged",this);
      this.modelChanged();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function destroy()
   {
      this._oBag.destroy();
      this.gapi.hideTooltip();
   }
   function callClose()
   {
      this.api.network.Exchange.leave();
      return true;
   }
   function createChildren()
   {
      this._bMakeAll = false;
      this._mcPlacer._visible = false;
      this._oBag = new dofus.graphics.gapi.ui.craft.CraftBag(this,this.api,CLASS_NAME,"_btnFilterRessoureces");
      this.showPreview(undefined,false);
      this._winCraftViewer.swapDepths(this.getNextHighestDepth());
      this.showCraftViewer(false);
      this.showBottom(false);
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.saveGridMaxSize});
      this.addToQueue({object:this,method:this.initData});
      this.hideItemViewer(true);
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.initGridWidth});
   }
   function addListeners()
   {
      this._oBag.addListeners();
      this._oBag.addItemTooltips(this._cgGrid);
      this._oBag.addItemTooltips(this._cgLocal);
      this._oBag.addItemTooltips(this._cgDistant);
      this._cgGrid.addEventListener("dblClickItem",this);
      this._cgGrid.addEventListener("dropItem",this);
      this._cgGrid.addEventListener("dragItem",this);
      this._cgGrid.addEventListener("selectItem",this);
      this._cgLocal.addEventListener("dblClickItem",this);
      this._cgLocal.addEventListener("dropItem",this);
      this._cgLocal.addEventListener("dragItem",this);
      this._cgLocal.addEventListener("selectItem",this);
      this._cgDistant.addEventListener("selectItem",this);
      this._btnClose.addEventListener("click",this);
      this._btnQuantity.addEventListener("click",this);
      this._btnTries.addEventListener("click",this);
      this._btnApplyRunes.addEventListener("click",this);
      this.api.datacenter.Exchange.addEventListener("localKamaChange",this);
      this.api.datacenter.Exchange.addEventListener("distantKamaChange",this);
      this._btnValidate.addEventListener("click",this);
      this._btnCraft.addEventListener("click",this);
      this._btnMemoryRecall.addEventListener("click",this);
      this._ctrPreview.addEventListener("over",this);
      this._ctrPreview.addEventListener("out",this);
   }
   function initTexts()
   {
      this._winInventory.title = this.api.datacenter.Player.data.name;
      this._winDistant.title = this.api.datacenter.Sprites.getItemAt(this.api.datacenter.Exchange.distantPlayerID).name;
      this._btnValidate.label = this.api.lang.getText("COMBINE");
      this._btnCraft.label = this.api.lang.getText("RECEIPTS");
      this._btnQuantity.label = this.api.lang.getText("QUANTITY_SMALL") + ": 1";
      this._btnApplyRunes.label = this.api.lang.getText("APPLY_ONE_RUNE");
      this._btnTries.label = this.api.lang.getText("TRIES_WORD") + ": 1";
      this._lblNewObject.text = this.api.lang.getText("CRAFTED_ITEM");
      this._winCraftViewer.title = this.api.lang.getText("RECEIPTS_FROM_JOB");
      this._lblSkill.text = this.api.lang.getText("SKILL") + " : " + this.api.lang.getSkillText(this._nSkillId).d;
   }
   function initData()
   {
      this.dataProvider = this.api.datacenter.Exchange.inventory;
      this.localDataProvider = this.api.datacenter.Exchange.localGarbage;
      this.distantDataProvider = this.api.datacenter.Exchange.distantGarbage;
   }
   function saveGridMaxSize()
   {
      this._nMaxRight = this._winLocal._x + this._winLocal.width;
      this._nDistantToLocalWin = this._winLocal._x - this._winDistant._x;
      this._nLocalWinToCgLocal = this._cgLocal._x - this._winLocal._x;
      this._nCgLocalWinLocal = this._winLocal.width - this._cgLocal.width;
      this._nArrowToLocalWin = this._winLocal._x - this._mcArrow._x;
      this._nLblNewToDistantWin = this._lblNewObject._x - this._winDistant._x;
      this._nCgDistantToDistantWin = this._cgDistant._x - this._winDistant._x;
   }
   function showBottom(bShow)
   {
      this._winLocal._visible = bShow;
      this._mcArrow._visible = bShow;
      this._winDistant._visible = bShow;
      this._lblNewObject._visible = bShow;
      this._cgDistant._visible = bShow;
      this._cgLocal._visible = bShow;
   }
   function initGridWidth()
   {
      this._cgLocal.visibleColumnCount = this._nMaxItem;
      if(this._nMaxItem == undefined)
      {
         this._nMaxItem = 12;
      }
      var _loc2_ = GRID_CONTAINER_WIDTH * this._nMaxItem;
      var _loc3_ = Math.max(304,_loc2_);
      this._cgLocal.setSize(_loc2_);
      this._cgLocal._x = this._nMaxRight - _loc2_ - this._nCgLocalWinLocal / 2;
      this._winLocal.setSize(_loc3_ + this._nCgLocalWinLocal);
      this._winLocal._x = this._nMaxRight - _loc3_ - this._nCgLocalWinLocal;
      this._mcArrow._x = this._winLocal._x - this._nArrowToLocalWin;
      this._winDistant._x = this._winLocal._x - this._nDistantToLocalWin;
      this._lblNewObject._x = this._winDistant._x + this._nLblNewToDistantWin;
      this._cgDistant._x = this._winDistant._x + this._nCgDistantToDistantWin;
      this._ctrPreview._x = this._cgDistant._x;
      this._mcFiligrane._x = this._cgDistant._x;
      this.showBottom(true);
   }
   function updateData()
   {
      this._cgGrid.dataProvider = this._oBag.filter(this._eaDataProvider,this.isUseful);
   }
   function isUseful(oItem)
   {
      return this.api.kernel.GameManager.isItemUseful(oItem.unicID,this._nSkillId,this._nMaxItem);
   }
   function updateLocalData()
   {
      this._cgLocal.dataProvider = this._eaLocalDataProvider;
   }
   function updateDistantData()
   {
      this._cgDistant.dataProvider = this._eaDistantDataProvider;
      var oCrafted = this._cgDistant.getContainer(0).contentData;
      this.hideItemViewer(oCrafted == undefined);
      this._itvItemViewer.itemData = oCrafted;
      this._bInvalidateDistant = true;
   }
   function hideItemViewer(bHide)
   {
      this._itvItemViewer._visible = !bHide;
      this._winItemViewer._visible = !bHide;
   }
   function validateDrop(sTargetGrid, oItem, nValue)
   {
      if(nValue < 1 || nValue == undefined)
      {
         return undefined;
      }
      if(nValue > oItem.Quantity)
      {
         nValue = oItem.Quantity;
      }
      switch(sTargetGrid)
      {
         case "_cgGrid":
            this.api.network.Exchange.movementItem(false,oItem.ID,nValue);
            break;
         case "_cgLocal":
            this.api.network.Exchange.movementItem(true,oItem.ID,nValue);
      }
      if(this._bInvalidateDistant)
      {
         this.api.datacenter.Exchange.clearDistantGarbage();
         this._bInvalidateDistant = false;
      }
   }
   function setReady()
   {
      if(this.api.datacenter.Exchange.localGarbage.length == 0)
      {
         return undefined;
      }
      this.api.network.Exchange.ready();
   }
   function canDropInGarbage(oItem)
   {
      var _loc3_ = this.api.datacenter.Exchange.localGarbage.findFirstItem("ID",oItem.ID);
      var _loc4_ = this.api.datacenter.Exchange.localGarbage.length;
      if(_loc3_.index == -1 && _loc4_ >= this._nMaxItem)
      {
         return false;
      }
      return true;
   }
   function showCraftViewer(bShow)
   {
      var _loc3_;
      if(bShow)
      {
         _loc3_ = this.attachMovie("RecipeViewer","_cvCraftViewer",this.getNextHighestDepth());
         _loc3_._x = this._mcPlacer._x;
         _loc3_._y = this._mcPlacer._y;
         _loc3_.skill = new dofus.datacenter.Skill(this._nSkillId,this._nMaxItem);
      }
      else
      {
         this._cvCraftViewer.removeMovieClip();
      }
      this._winCraftViewer._visible = bShow;
      this._btnCraft.selected = bShow;
   }
   function addCraft(nTargetItemId)
   {
      if(!this._bIsLooping)
      {
         dofus.graphics.gapi.ui.craft.RecipePlacer.place(this.api,this._nSkillId,nTargetItemId,this._eaDataProvider,this._eaLocalDataProvider);
      }
   }
   function recordGarbage()
   {
      this._aGarbageMemory = new Array();
      var _loc2_ = 0;
      var _loc3_;
      while(_loc2_ < this._eaLocalDataProvider.length)
      {
         _loc3_ = this._eaLocalDataProvider[_loc2_];
         this._aGarbageMemory.push({id:_loc3_.ID,quantity:_loc3_.Quantity});
         _loc2_ = _loc2_ + 1;
      }
   }
   function cleanGarbage()
   {
      var _loc2_ = 0;
      var _loc3_;
      while(_loc2_ < this._eaLocalDataProvider.length)
      {
         _loc3_ = this._eaLocalDataProvider[_loc2_];
         this.api.network.Exchange.movementItem(false,_loc3_.ID,_loc3_.Quantity);
         _loc2_ = _loc2_ + 1;
      }
   }
   function recallGarbageMemory()
   {
      if(this._aGarbageMemory == undefined || this._aGarbageMemory.length == 0)
      {
         return false;
      }
      this.cleanGarbage();
      var _loc2_ = 0;
      var _loc3_;
      var _loc4_;
      while(_loc2_ < this._aGarbageMemory.length)
      {
         _loc3_ = this._aGarbageMemory[_loc2_];
         _loc4_ = this._eaDataProvider.findFirstItem("ID",_loc3_.id);
         if(_loc4_.index == -1)
         {
            this.api.kernel.showMessage(undefined,this.api.lang.getText("CRAFT_NO_RESOURCE"),"ERROR_BOX",{name:"NotEnougth"});
            return false;
         }
         if(_loc4_.item.Quantity < _loc3_.quantity)
         {
            this.api.kernel.showMessage(undefined,this.api.lang.getText("CRAFT_NOT_ENOUGHT",[_loc4_.item.name]),"ERROR_BOX",{name:"NotEnougth"});
            return false;
         }
         this.api.network.Exchange.movementItem(true,_loc4_.item.ID,_loc3_.quantity);
         _loc2_ = _loc2_ + 1;
      }
      return true;
   }
   function nextCraft()
   {
      ank.utils.Timer.setTimer(this,"doNextCraft",this,this.doNextCraft,250);
   }
   function doNextCraft()
   {
      if(this.recallGarbageMemory() == false)
      {
         this.stopMakeAll();
      }
   }
   function stopMakeAll()
   {
      ank.utils.Timer.removeTimer(this,"doNextCraft");
      this._bMakeAll = false;
      this._cgLocal.dataProvider = this.api.datacenter.Exchange.localGarbage;
      this.updateData();
      this.updateDistantData();
   }
   function showPreview(item, b)
   {
      if(this._ctrPreview.contentPath == undefined)
      {
         return undefined;
      }
      this._mcFiligrane._visible = b;
      this._ctrPreview._visible = b;
      this._ctrPreview.contentPath = !b ? "" : item.iconFile;
      this._cgDistant._visible = !b;
      this._mcFiligrane.itemName = item.name;
   }
   function modelChanged(oEvent)
   {
      var _loc3_;
      switch(oEvent.target)
      {
         case this._eaLocalDataProvider:
            if(this._bMakeAll)
            {
               if(this._eaLocalDataProvider.length == 0)
               {
                  this.nextCraft();
               }
               else if(this._aGarbageMemory.length != undefined && this._aGarbageMemory.length == this._eaLocalDataProvider.length)
               {
                  this.setReady();
               }
            }
            else
            {
               this.updateLocalData();
               _loc3_ = this.api.kernel.GameManager.analyseReceipts(this.api.kernel.GameManager.mergeUnicItemInInventory(this._eaLocalDataProvider),this._nSkillId,this._nMaxItem);
               if(_loc3_ != undefined)
               {
                  this.showPreview(new dofus.datacenter.Item(-1,_loc3_,1,0,"",0),true);
               }
               else
               {
                  this.showPreview(undefined,false);
               }
            }
            return;
         case this._eaDistantDataProvider:
            if(!this._bMakeAll && !this._bIsLooping)
            {
               this.updateDistantData();
            }
            return;
         case this._eaDataProvider:
            if(!this._bMakeAll && !this._bIsLooping)
            {
               this.updateData();
            }
            return;
         default:
            if(!this._bMakeAll && !this._bIsLooping)
            {
               this.updateData();
               this.updateLocalData();
               this.updateDistantData();
            }
            return;
      }
   }
   function over(oEvent)
   {
      if(this._mcFiligrane.itemName != undefined)
      {
         this.gapi.showTooltip(this._mcFiligrane.itemName,this._ctrPreview,-22);
      }
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
   function onCraftLoopEnd()
   {
      this.setLooping(false);
      this.onQuantityChange(1);
      this._btnTries.label = this.api.lang.getText("TRIES_WORD") + ": 1";
      this.updateData();
   }
   function onCraftLoopStart()
   {
      this.setLooping(true);
   }
   function onCraftLoop(nDone)
   {
      this.updateData();
   }
   // Pendant une série, seul l'arrêt reste possible
   function setLooping(bLooping)
   {
      this._bIsLooping = bLooping;
      this._btnValidate.label = this.api.lang.getText(!bLooping ? "COMBINE" : "STOP_WORD");
      this._btnApplyRunes.label = this.api.lang.getText(!bLooping ? "APPLY_ONE_RUNE" : "STOP_WORD");
      this._btnQuantity.enabled = !bLooping;
      this._btnMemoryRecall.enabled = !bLooping;
      this._btnCraft.enabled = !bLooping;
      this._btnTries.enabled = !bLooping;
      this._btnSearch.enabled = !bLooping;
      if(bLooping)
      {
         this._oBag.closeSearch();
      }
      this.setMovieClipTransform(this._winLocal,!bLooping ? UNLOCKED_COLOR : LOCKED_COLOR);
   }
   function onQuantityChange(nQuantity)
   {
      this._nCurrentQuantity = nQuantity;
      this._btnQuantity.label = this.api.lang.getText("QUANTITY_SMALL") + ": " + nQuantity;
   }
   function click(oEvent)
   {
      if(oEvent.target == this._btnClose)
      {
         this.callClose();
         return undefined;
      }
      var _loc3_;
      var _loc4_;
      var _loc5_;
      var _loc8_;
      var _loc7_;
      var _loc9_;
      var _loc6_;
      var _loc10_;
      if(oEvent.target == this._btnQuantity)
      {
         _loc3_ = 99;
         _loc4_ = 0;
         _loc5_ = 10000000;
         _loc8_ = 0;
         while(_loc8_ < this._eaLocalDataProvider.length)
         {
            _loc7_ = false;
            _loc9_ = 0;
            while(_loc9_ < this._eaDataProvider.length)
            {
               if(this._eaLocalDataProvider[_loc8_].ID == this._eaDataProvider[_loc9_].ID)
               {
                  _loc7_ = true;
                  _loc6_ = Math.floor(this._eaDataProvider[_loc9_].Quantity / this._eaLocalDataProvider[_loc8_].Quantity);
                  if(_loc6_ < _loc5_)
                  {
                     _loc5_ = _loc6_;
                  }
               }
               _loc9_ = _loc9_ + 1;
            }
            if(!_loc7_)
            {
               break;
            }
            _loc8_ = _loc8_ + 1;
         }
         if(_loc7_)
         {
            _loc4_ = 1;
            _loc3_ = _loc5_ + 1;
            if(_loc4_ > _loc5_)
            {
               _loc4_ = _loc5_;
            }
         }
         else
         {
            _loc3_ = 0;
            _loc4_ = 0;
         }
         _loc10_ = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:1,max:_loc3_,params:{targetType:"repeat"}});
         _loc10_.addEventListener("validate",this);
         return undefined;
      }
      var _loc11_;
      if(oEvent.target == this._btnTries)
      {
         _loc11_ = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:1,max:99,params:{targetType:"tries"}});
         _loc11_.addEventListener("validate",this);
         return undefined;
      }
      var _loc12_;
      if(oEvent.target == this._btnValidate || oEvent.target == this._btnApplyRunes)
      {
         if(this._bIsLooping)
         {
            this.api.network.Exchange.stopRepeatCraft();
            return undefined;
         }
         if(this._eaLocalDataProvider.length == 0)
         {
            return undefined;
         }
         _loc12_ = this.api.kernel.GameManager.analyseReceipts(this.api.kernel.GameManager.mergeUnicItemInInventory(this._eaLocalDataProvider),this._nSkillId,this._nMaxItem);
         if(_loc12_ == undefined && this.api.kernel.OptionsManager.getOption("AskForWrongCraft"))
         {
            this.api.kernel.showMessage(this.api.lang.getText("INFORMATIONS"),this.api.lang.getText("WRONG_CRAFT_CONFIRM"),"CAUTION_YESNO",{name:"confirmWrongCraft",listener:this});
         }
         else
         {
            this.validCraft();
         }
         return undefined;
      }
      if(oEvent.target == this._btnCraft)
      {
         this.showCraftViewer(oEvent.target.selected);
         return undefined;
      }
      if(oEvent.target == this._btnMemoryRecall)
      {
         this.api.network.Exchange.replayCraft();
      }
   }
   // La quantité est connue du serveur : il refait la recette de lui-même
   function validCraft()
   {
      if(this._nCurrentQuantity > 1)
      {
         this.showCraftViewer(false);
      }
      this.recordGarbage();
      this.setReady();
   }
   function updateForgemagusResult(oItem)
   {
      var _loc3_ = new ank.utils.ExtendedArray();
      _loc3_.push(oItem);
      this.distantDataProvider = _loc3_;
   }
   function dblClickItem(oEvent)
   {
      var _loc3_ = oEvent.target.contentData;
      if(_loc3_ == undefined || this._bIsLooping)
      {
         return undefined;
      }
      var _loc4_ = !Key.isDown(Key.CONTROL) ? 1 : _loc3_.Quantity;
      var _loc5_ = oEvent.owner._name;
      switch(_loc5_)
      {
         case "_cgGrid":
            if(this.canDropInGarbage(_loc3_))
            {
               this.validateDrop("_cgLocal",_loc3_,_loc4_);
            }
            break;
         case "_cgLocal":
            this.validateDrop("_cgGrid",_loc3_,_loc4_);
         default:
            return;
      }
   }
   function dragItem(oEvent)
   {
      this.gapi.removeCursor();
      if(oEvent.target.contentData == undefined)
      {
         return undefined;
      }
      this.gapi.setCursor(oEvent.target.contentData);
   }
   function dropItem(oEvent)
   {
      var _loc3_ = this.gapi.getCursor();
      if(_loc3_ == undefined)
      {
         return undefined;
      }
      this.gapi.removeCursor();
      if(this._bIsLooping)
      {
         return undefined;
      }
      var _loc4_ = oEvent.target._parent._parent._name;
      switch(_loc4_)
      {
         case "_cgGrid":
            if(_loc3_.position == -1)
            {
               return undefined;
            }
            break;
         case "_cgLocal":
            if(_loc3_.position == -2)
            {
               return undefined;
            }
            if(!this.canDropInGarbage(_loc3_))
            {
               return undefined;
            }
      }
      var _loc5_;
      if(_loc3_.Quantity > 1)
      {
         _loc5_ = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:1,max:_loc3_.Quantity,params:{targetType:"item",oItem:_loc3_,targetGrid:_loc4_}});
         _loc5_.addEventListener("validate",this);
      }
      else
      {
         this.validateDrop(_loc4_,_loc3_,1);
      }
   }
   function selectItem(oEvent)
   {
      if(oEvent.target.contentData == undefined)
      {
         this.hideItemViewer(true);
      }
      else
      {
         if(Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY))
         {
            this.api.kernel.GameManager.insertItemInChat(oEvent.target.contentData);
            return undefined;
         }
         this.hideItemViewer(false);
         this._itvItemViewer.itemData = oEvent.target.contentData;
      }
   }
   function validate(oEvent)
   {
      var _loc3_;
      switch(oEvent.params.targetType)
      {
         case "item":
            this.validateDrop(oEvent.params.targetGrid,oEvent.params.oItem,oEvent.value);
            break;
         case "repeat":
            _loc3_ = Number(oEvent.value);
            if(_loc3_ < 1 || (_loc3_ == undefined || _global.isNaN(_loc3_)))
            {
               _loc3_ = 1;
            }
            this.api.network.Exchange.setQuantity(_loc3_);
         default:
            return;
      }
   }
   function yes()
   {
      this.validCraft();
   }
}
