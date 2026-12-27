// L'atelier partagé de Dofus Retro (EMU129-143) : le client pose tous les ingrédients, choisit combien d'objets il
// commande et ce qu'il paie pour chacun ; l'artisan choisit de signer, ou non, avec ses runes de signature
class dofus.graphics.gapi.ui.SecureCraft extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _bFiligraneVisible;
   var _bIsLooping;
   var _btnClose;
   var _btnCraft;
   var _btnMarked;
   var _btnPayIfSuccessKama;
   var _btnPayKama;
   var _btnPrivateMessage;
   var _btnQuantity;
   var _btnValidate;
   var _cgCoop;
   var _cgDistant;
   var _cgGrid;
   var _cgLocal;
   var _ctrMarkRuneDistant;
   var _ctrMarkRuneLocal;
   var _ctrPreview;
   var _cvCraftViewer;
   var _eaCoopDataProvider;
   var _eaDataProvider;
   var _eaDistantDataProvider;
   var _eaLocalDataProvider;
   var _eaReadyDataProvider;
   var _itvItemViewer;
   var _lblKama;
   var _lblNewObject;
   var _lblPay;
   var _lblPayIfSuccess;
   var _lblPayIfSuccessKama;
   var _lblPayIfSuccessKamaTotal;
   var _lblPayKama;
   var _lblPayKamaTotal;
   var _lblQty1;
   var _lblQty2;
   var _lblSkill;
   var _mcFiligrane;
   var _mcPlacer;
   var _mcPods;
   var _nForgemagusItemType;
   var _nJobLevel;
   var _nMaxItem;
   var _nSkillId;
   var _oBag;
   var _parent;
   var _symbolKama;
   var _txtUseMarkRune;
   var _winCoop;
   var _winCraftViewer;
   var _winCrafter;
   var _winCustomer;
   var _winDistant;
   var _winInventory;
   var _winItemViewer;
   var _winMarked;
   var _winPay;
   var addToQueue;
   var api;
   var attachMovie;
   var createEmptyMovieClip;
   var gapi;
   var getNextHighestDepth;
   var setMovieClipTransform;
   static var CLASS_NAME = "SecureCraft";
   static var READY_COLOR = {ra:70,rb:0,ga:70,gb:0,ba:70,bb:0};
   static var NON_READY_COLOR = {ra:100,rb:0,ga:100,gb:0,ba:100,bb:0};
   static var GRID_CONTAINER_WIDTH = 33;
   static var VISIBLE_CONTAINERS = 8;
   static var DELAY_BEFORE_VALIDATE = 3000;
   static var SIGNATURE_RUNE = 7508;
   // Payer de toute façon, ou seulement si la fabrication réussit
   static var PAY = 1;
   static var PAY_IF_SUCCESS = 2;
   var _bInvalidateCoop = false;
   var _nAskedPayment = 1;
   var _nCurrentQuantity = 1;
   var _nKamaPayment = 0;
   var _nKamaPaymentIfSuccess = 0;
   function SecureCraft()
   {
      super();
   }
   function set jobLevel(nJobLevel)
   {
      this._nJobLevel = Number(nJobLevel);
   }
   function set maxItem(nMaxItem)
   {
      this._nMaxItem = Number(nMaxItem);
   }
   function set skillId(nSkillId)
   {
      this._nSkillId = Number(nSkillId);
      this._nForgemagusItemType = _global.API.lang.getSkillForgemagus(this._nSkillId);
   }
   function get isClient()
   {
      return this.api.datacenter.Basics.aks_exchange_echangeType == 13;
   }
   function set dataProvider(eaDataProvider)
   {
      this._eaDataProvider.removeEventListener("modelChanged",this);
      this._eaDataProvider = eaDataProvider;
      this._eaDataProvider.addEventListener("modelChanged",this);
      this.modelChanged({target:this._eaDataProvider});
   }
   function set localDataProvider(eaLocalDataProvider)
   {
      this._eaLocalDataProvider.removeEventListener("modelChanged",this);
      this._eaLocalDataProvider = eaLocalDataProvider;
      this._eaLocalDataProvider.addEventListener("modelChanged",this);
      this.modelChanged({target:this._eaLocalDataProvider});
   }
   function set distantDataProvider(eaDistantDataProvider)
   {
      this._eaDistantDataProvider.removeEventListener("modelChanged",this);
      this._eaDistantDataProvider = eaDistantDataProvider;
      this._eaDistantDataProvider.addEventListener("modelChanged",this);
      this.modelChanged({target:this._eaDistantDataProvider});
   }
   function set coopDataProvider(eaCoopDataProvider)
   {
      this._eaCoopDataProvider.removeEventListener("modelChanged",this);
      this._eaCoopDataProvider = eaCoopDataProvider;
      this._eaCoopDataProvider.addEventListener("modelChanged",this);
      this.modelChanged({target:this._eaCoopDataProvider});
   }
   function set readyDataProvider(eaReadyDataProvider)
   {
      this._eaReadyDataProvider.removeEventListener("modelChanged",this);
      this._eaReadyDataProvider = eaReadyDataProvider;
      this._eaReadyDataProvider.addEventListener("modelChanged",this);
      this.modelChanged();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function destroy()
   {
      ank.utils.Timer.removeTimer(this,"securecraft");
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
      this._bIsLooping = false;
      this._mcPlacer._visible = false;
      this._oBag = new dofus.graphics.gapi.ui.craft.CraftBag(this,this.api,CLASS_NAME,"_btnFilterRessoureces");
      this._btnPayKama = this.createPayButton("_btnPayKama",this._lblPayKama,PAY);
      this._btnPayIfSuccessKama = this.createPayButton("_btnPayIfSuccessKama",this._lblPayIfSuccessKama,PAY_IF_SUCCESS);
      this._winCraftViewer.swapDepths(this.getNextHighestDepth());
      this.showPreview(undefined,false);
      this.showCraftViewer(false);
      this.hideItemViewer(true);
      this.showRole();
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.initGridWidth});
   }
   // Champ de kamas du client : un clic demande la somme
   function createPayButton(sName, lblKama, nPayment)
   {
      var mcButton = this.createEmptyMovieClip(sName,this.getNextHighestDepth());
      mcButton.beginFill(16777215,18);
      mcButton.moveTo(lblKama._x,lblKama._y - 1);
      mcButton.lineTo(lblKama._x + 70,lblKama._y - 1);
      mcButton.lineTo(lblKama._x + 70,lblKama._y + 17);
      mcButton.lineTo(lblKama._x,lblKama._y + 17);
      mcButton.endFill();
      mcButton.payment = nPayment;
      mcButton.onRelease = function()
      {
         this._parent.askKamaQuantity(this.payment);
      };
      return mcButton;
   }
   // Le client voit son sac et la case de signature de l'artisan ; l'artisan voit les ingrédients du client
   function showRole()
   {
      var bClient = this.isClient;
      this._winInventory._visible = bClient;
      this._cgGrid._visible = bClient;
      this._lblKama._visible = bClient;
      this._symbolKama._visible = bClient;
      this._mcPods._visible = bClient;
      this._oBag.setVisible(bClient);
      this._cgLocal._visible = bClient;
      this._winCustomer._visible = bClient;
      this._winMarked._visible = bClient;
      this._ctrMarkRuneDistant._visible = bClient;
      this._btnPayKama._visible = bClient;
      this._btnPayIfSuccessKama._visible = bClient;
      this._btnQuantity._visible = bClient;
      this._winCrafter._visible = !bClient;
      this._ctrMarkRuneLocal._visible = !bClient;
      this._txtUseMarkRune._visible = !bClient;
      this._btnMarked._visible = !bClient;
      this._winDistant._visible = !bClient;
      this._cgDistant._visible = !bClient;
   }
   function addListeners()
   {
      if(this.isClient)
      {
         this._oBag.addListeners();
      }
      this.listenToGrid(this._cgGrid,true);
      this.listenToGrid(this._cgLocal,true);
      this.listenToGrid(this._cgDistant,false);
      this.listenToGrid(this._cgCoop,false);
      this._btnClose.addEventListener("click",this);
      this._btnQuantity.addEventListener("click",this);
      this._btnValidate.addEventListener("click",this);
      this._btnCraft.addEventListener("click",this);
      this._btnPrivateMessage.addEventListener("click",this);
      this._btnMarked.addEventListener("click",this);
      this.api.datacenter.Exchange.addEventListener("payKamaChange",this);
      this.api.datacenter.Exchange.addEventListener("payIfSuccessKamaChange",this);
      this._mcFiligrane.onRollOver = function()
      {
         this._parent.showPreviewName();
      };
      this._mcFiligrane.onRollOut = function()
      {
         this._parent.gapi.hideTooltip();
      };
   }
   function listenToGrid(cgItems, bMovable)
   {
      this._oBag.addItemTooltips(cgItems);
      cgItems.addEventListener("selectItem",this);
      if(bMovable)
      {
         cgItems.addEventListener("dblClickItem",this);
         cgItems.addEventListener("dropItem",this);
         cgItems.addEventListener("dragItem",this);
      }
   }
   function initTexts()
   {
      var sPlayer = this.api.datacenter.Player.data.name;
      var sPartner = this.partnerName;
      this._winInventory.title = sPlayer;
      this._winCrafter.title = sPlayer;
      this._winDistant.title = sPartner;
      this._winMarked.title = sPartner;
      this._winPay.title = this.api.lang.getText("ORDER");
      this._winCraftViewer.title = this.api.lang.getText("RECEIPTS_FROM_JOB");
      this._btnValidate.label = this.api.lang.getText("COMBINE");
      this._btnCraft.label = this.api.lang.getText("RECEIPTS");
      this._btnPrivateMessage.label = this.api.lang.getText("WISPER_MESSAGE");
      this._lblNewObject.text = this.api.lang.getText("CRAFTED_ITEM");
      this._lblSkill.text = this.api.lang.getText("SKILL") + " : " + this.api.lang.getSkillText(this._nSkillId).d + " (" + this.api.lang.getText("LEVEL") + " : " + this._nJobLevel + ")";
      this._lblPay.text = this.api.lang.getText("PAY");
      this._lblPayIfSuccess.text = this.api.lang.getText("GRANT_IF_SUCCESS");
      this._txtUseMarkRune.text = this.api.lang.getText("USE_MARKED_RUNE_IN_CRAFT");
      this.showOrder();
   }
   function get partnerName()
   {
      return this.api.datacenter.Sprites.getItemAt(this.api.datacenter.Exchange.distantPlayerID).name;
   }
   function initData()
   {
      this.dataProvider = this.api.datacenter.Exchange.inventory;
      this.localDataProvider = this.api.datacenter.Exchange.localGarbage;
      this.distantDataProvider = this.api.datacenter.Exchange.distantGarbage;
      this.coopDataProvider = this.api.datacenter.Exchange.coopGarbage;
      this.readyDataProvider = this.api.datacenter.Exchange.readyStates;
      this.showSignature(false);
      this.showPreview(undefined,false);
   }
   function updateInventory()
   {
      this.api.datacenter.Exchange.inventory = this.api.datacenter.Player.Inventory.clone();
      this.dataProvider = this.api.datacenter.Exchange.inventory;
      this.showSignature(this._btnMarked.selected);
   }
   function initGridWidth()
   {
      if(this._nMaxItem == undefined)
      {
         this._nMaxItem = 9;
      }
      var nColumns = Math.min(VISIBLE_CONTAINERS,this._nMaxItem);
      var nWidth = GRID_CONTAINER_WIDTH * nColumns;
      this._cgLocal.visibleColumnCount = nColumns;
      this._cgDistant.visibleColumnCount = nColumns;
      this._cgLocal.setSize(nWidth);
      this._cgLocal._x = this._winCustomer._x + this._winCustomer.width - nWidth - 10;
      this._cgDistant.setSize(nWidth);
      this._cgDistant._x = this._winDistant._x + 10;
   }
   function updateData()
   {
      if(this.isClient)
      {
         this._cgGrid.dataProvider = this._oBag.filter(this._eaDataProvider,this.isUseful);
      }
   }
   function isUseful(oItem)
   {
      return this.api.kernel.GameManager.isItemUseful(oItem.unicID,this._nSkillId,this._nMaxItem);
   }
   function updateLocalData()
   {
      this._cgLocal.dataProvider = this._eaLocalDataProvider;
      this._bInvalidateCoop = true;
      this.delayValidation();
   }
   function updateDistantData()
   {
      this._cgDistant.dataProvider = this._eaDistantDataProvider;
      this._bInvalidateCoop = true;
      this.delayValidation();
   }
   function updateCoopData()
   {
      this._cgCoop.dataProvider = this._eaCoopDataProvider;
      this._mcFiligrane._visible = this._bFiligraneVisible = this._eaCoopDataProvider == undefined;
      var oCrafted = this._cgCoop.getContainer(0).contentData;
      if(oCrafted != undefined)
      {
         this.hideItemViewer(false);
         this._itvItemViewer.itemData = oCrafted;
      }
   }
   function updateReadyState()
   {
      var oOwnColor = !this._eaReadyDataProvider[0] ? NON_READY_COLOR : READY_COLOR;
      var oPartnerColor = !this._eaReadyDataProvider[1] ? NON_READY_COLOR : READY_COLOR;
      this.colorAll([this._winCrafter,this._ctrMarkRuneLocal,this._btnMarked,this._winCustomer,this._btnValidate,this._cgLocal],oOwnColor);
      this.colorAll([this._winMarked,this._ctrMarkRuneDistant,this._winDistant,this._cgDistant],oPartnerColor);
   }
   function colorAll(aClips, oColor)
   {
      var i = 0;
      while(i < aClips.length)
      {
         this.setMovieClipTransform(aClips[i],oColor);
         i = i + 1;
      }
   }
   // Chaque changement laisse à l'autre le temps de le voir avant de valider
   function delayValidation()
   {
      if(this._bIsLooping)
      {
         return undefined;
      }
      this.hideButtonValidate(true);
      ank.utils.Timer.setTimer(this,"securecraft",this,this.hideButtonValidate,DELAY_BEFORE_VALIDATE,[false]);
   }
   function hideButtonValidate(bHide)
   {
      this.setMovieClipTransform(this._btnValidate,!bHide ? NON_READY_COLOR : READY_COLOR);
      this._btnValidate.enabled = !bHide;
   }
   function hideItemViewer(bHide)
   {
      this._itvItemViewer._visible = !bHide;
      this._winItemViewer._visible = !bHide;
   }
   function validateDrop(sToGrid, oItem, nValue)
   {
      if(!this.isClient || this._bIsLooping || nValue == undefined || nValue < 1)
      {
         return undefined;
      }
      this.api.network.Exchange.movementItem(sToGrid == "_cgLocal",oItem.ID,Math.min(nValue,oItem.Quantity));
      if(this._bInvalidateCoop)
      {
         this.api.datacenter.Exchange.clearCoopGarbage();
         this._bInvalidateCoop = false;
      }
   }
   function setReady()
   {
      var _loc2_ = this.getTotalCraftInventory();
      if(_loc2_.length == 0)
      {
         return undefined;
      }
      if(_loc2_.length > this._nMaxItem)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("NOT_ENOUGHT_CRAFT_SLOT",[this._nMaxItem]),"ERROR_BOX",{name:"NotEnoughtCraftSlot"});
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
      this._cvCraftViewer.removeMovieClip();
      if(bShow)
      {
         this._cvCraftViewer = this.attachMovie("RecipeViewer","_cvCraftViewer",this.getNextHighestDepth(),{_x:this._mcPlacer._x,_y:this._mcPlacer._y});
         this._cvCraftViewer.skill = new dofus.datacenter.Skill(this._nSkillId,this._nMaxItem);
      }
      this._winCraftViewer._visible = bShow;
      this._btnCraft.selected = bShow;
   }
   function showPreview(item, b)
   {
      if(this._ctrPreview.contentPath == undefined)
      {
         return undefined;
      }
      this._mcFiligrane._visible = this._bFiligraneVisible = b;
      this._ctrPreview._visible = b;
      this._ctrPreview.contentPath = !b ? "" : item.iconFile;
      this._mcFiligrane.itemName = item.name;
   }
   function updatePreview()
   {
      var _loc2_ = this.api.kernel.GameManager.analyseReceipts(this.getTotalCraftInventory(),this._nSkillId,this._nMaxItem);
      if(_loc2_ != undefined)
      {
         this.showPreview(new dofus.datacenter.Item(-1,_loc2_,1,0,"",0),true);
      }
      else
      {
         this.showPreview(undefined,false);
      }
   }
   function showPreviewName()
   {
      if(this._mcFiligrane.itemName != undefined)
      {
         this.gapi.showTooltip(this._mcFiligrane.itemName,this._ctrPreview,-22);
      }
   }
   function getTotalCraftInventory()
   {
      var _loc2_ = this.api.kernel.GameManager;
      return _loc2_.mergeUnicItemInInventory(_loc2_.mergeTwoInventory(this._eaLocalDataProvider,this._eaDistantDataProvider));
   }
   function canUseItemInCraft(oItem)
   {
      if(this._nForgemagusItemType == undefined || this.isNotForgemagus())
      {
         return true;
      }
      if(oItem.type == 78)
      {
         return true;
      }
      var _loc3_ = false;
      var _loc4_ = 0;
      while(_loc4_ < dofus.graphics.gapi.ui.ForgemagusCraft.ITEMS_ALLOWED_AS_SIGNATURE.length)
      {
         if(dofus.graphics.gapi.ui.ForgemagusCraft.ITEMS_ALLOWED_AS_SIGNATURE[_loc4_] == oItem.unicID)
         {
            return true;
         }
         _loc4_ = _loc4_ + 1;
      }
      var _loc5_ = 0;
      while(_loc5_ < dofus.graphics.gapi.ui.ForgemagusCraft.TYPES_ALLOWED_AS_COMPONENT.length)
      {
         if(dofus.graphics.gapi.ui.ForgemagusCraft.TYPES_ALLOWED_AS_COMPONENT[_loc5_] == oItem.type)
         {
            return true;
         }
         _loc5_ = _loc5_ + 1;
      }
      if(this._nForgemagusItemType != oItem.type || !oItem.enhanceable)
      {
         return false;
      }
      return true;
   }
   function isNotForgemagus()
   {
      return _global.isNaN(this._nForgemagusItemType);
   }
   function addCraft(nTargetItemId)
   {
      if(this.isClient && !this._bIsLooping)
      {
         dofus.graphics.gapi.ui.craft.RecipePlacer.place(this.api,this._nSkillId,nTargetItemId,this._eaDataProvider,this._eaLocalDataProvider);
      }
   }
   function validCraft()
   {
      this.showCraftViewer(false);
      this.setReady();
   }
   // --- La commande : combien d'objets, et le paiement de chacun
   function formatKamas(nKamas)
   {
      return new ank.utils.ExtendedString(nKamas).addMiddleChar(this.api.lang.getConfigText("THOUSAND_SEPARATOR"),3);
   }
   function showOrder()
   {
      this._btnQuantity.label = this.api.lang.getText("QUANTITY_SMALL") + ": " + this._nCurrentQuantity;
      this._lblQty1.text = String(this._nCurrentQuantity);
      this._lblQty2.text = String(this._nCurrentQuantity);
      this._lblPayKama.text = this.formatKamas(this._nKamaPayment);
      this._lblPayIfSuccessKama.text = this.formatKamas(this._nKamaPaymentIfSuccess);
      this._lblPayKamaTotal.text = this.formatKamas(this._nKamaPayment * this._nCurrentQuantity);
      this._lblPayIfSuccessKamaTotal.text = this.formatKamas(this._nKamaPaymentIfSuccess * this._nCurrentQuantity);
      if(this.isClient)
      {
         this._lblKama.text = this.formatKamas(this.api.datacenter.Player.Kama - (this._nKamaPayment + this._nKamaPaymentIfSuccess) * this._nCurrentQuantity);
      }
   }
   function askKamaQuantity(nPayment)
   {
      if(this._bIsLooping)
      {
         return undefined;
      }
      this._nAskedPayment = nPayment;
      var nCurrent = nPayment != PAY ? this._nKamaPaymentIfSuccess : this._nKamaPayment;
      var nOther = nPayment != PAY ? this._nKamaPayment : this._nKamaPaymentIfSuccess;
      var nMax = Math.floor(this.api.datacenter.Player.Kama / this._nCurrentQuantity) - nOther;
      var mcPopup = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:nCurrent,min:0,max:Math.max(0,nMax),params:{targetType:"kama"}});
      mcPopup.addEventListener("validate",this);
   }
   function payKamaChange(oEvent)
   {
      this._nKamaPayment = !_global.isNaN(oEvent.value) ? Number(oEvent.value) : 0;
      this.showOrder();
      this.delayValidation();
   }
   function payIfSuccessKamaChange(oEvent)
   {
      this._nKamaPaymentIfSuccess = !_global.isNaN(oEvent.value) ? Number(oEvent.value) : 0;
      this.showOrder();
      this.delayValidation();
   }
   function askQuantity()
   {
      var mcPopup = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:this._nCurrentQuantity,max:this.getMaxQuantity(),params:{targetType:"repeat"}});
      mcPopup.addEventListener("validate",this);
   }
   // Autant que le permettent les kamas et les ingrédients : ceux qui sont posés comptent pour une fois
   function getMaxQuantity()
   {
      var nKamas = this._nKamaPayment + this._nKamaPaymentIfSuccess;
      var nMax = nKamas != 0 ? Math.floor(this.api.datacenter.Player.Kama / nKamas) : 9999;
      var i = 0;
      while(i < this._eaLocalDataProvider.length)
      {
         var oPlaced = this._eaLocalDataProvider[i];
         var oLeft = this._eaDataProvider.findFirstItem("ID",oPlaced.ID);
         nMax = Math.min(nMax,1 + (oLeft.index == -1 ? 0 : Math.floor(oLeft.item.Quantity / oPlaced.Quantity)));
         i = i + 1;
      }
      return this._eaLocalDataProvider.length != 0 ? Math.max(1,nMax) : 1;
   }
   function onQuantityChange(nQuantity)
   {
      this._nCurrentQuantity = nQuantity;
      this.showOrder();
      this.delayValidation();
   }
   // --- La signature : l'artisan montre sa rune, le client voit si elle sert
   function onMarkChange(bMarked)
   {
      this.showSignature(bMarked);
      this.delayValidation();
   }
   function showSignature(bMarked)
   {
      this._btnMarked.selected = bMarked;
      var eaRune = new ank.utils.ExtendedArray();
      if(this.isClient)
      {
         if(bMarked)
         {
            eaRune.push(new dofus.datacenter.Item(0,SIGNATURE_RUNE,1));
         }
         this._ctrMarkRuneDistant.dataProvider = eaRune;
         return undefined;
      }
      var oRune = this.api.datacenter.Player.Inventory.findFirstItem("unicID",SIGNATURE_RUNE);
      if(oRune.index != -1)
      {
         eaRune.push(oRune.item);
      }
      this._ctrMarkRuneLocal.dataProvider = eaRune;
   }
   // --- Les séries, menées par le serveur
   function onCraftLoopStart()
   {
      this.setLooping(true);
   }
   function onCraftLoop(nDone)
   {
      this.updateData();
   }
   function onCraftLoopEnd()
   {
      this.setLooping(false);
      this.reset();
   }
   function setLooping(bLooping)
   {
      this._bIsLooping = bLooping;
      this._btnValidate.label = this.api.lang.getText(!bLooping ? "COMBINE" : "STOP_WORD");
      this._btnQuantity.enabled = !bLooping;
      this._btnMarked.enabled = !bLooping;
      if(bLooping)
      {
         ank.utils.Timer.removeTimer(this,"securecraft");
         this.hideButtonValidate(false);
      }
   }
   function reset()
   {
      var oExchange = this.api.datacenter.Exchange;
      oExchange.clearDistantGarbage();
      oExchange.payKama = 0;
      oExchange.payIfSuccessKama = 0;
      this._nCurrentQuantity = 1;
      this.showOrder();
      this.updateInventory();
   }
   function modelChanged(oEvent)
   {
      switch(oEvent.target)
      {
         case this._eaLocalDataProvider:
            this.updateLocalData();
            this.updatePreview();
            return;
         case this._eaDistantDataProvider:
            this.updateDistantData();
            this.updatePreview();
            if(this._eaDistantDataProvider.length > 0)
            {
               this._cgCoop.dataProvider = new ank.utils.ExtendedArray();
            }
            return;
         case this._eaDataProvider:
            this.updateData();
            this.updatePreview();
            return;
         case this._eaCoopDataProvider:
            this.updateCoopData();
            this.updatePreview();
            return;
         case this._eaReadyDataProvider:
            this.updateReadyState();
            return;
         default:
            this.updateData();
            this.updateLocalData();
            this.updateDistantData();
            this.updateCoopData();
            this.updatePreview();
            return;
      }
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnClose:
            this.callClose();
            return;
         case this._btnPrivateMessage:
            this.api.kernel.GameManager.askPrivateMessage(this.partnerName);
            return;
         case this._btnValidate:
            this.validateOrStop();
            return;
         case this._btnMarked:
            this.api.network.Exchange.markCraft(this._btnMarked.selected);
            return;
         case this._btnQuantity:
            this.askQuantity();
            return;
         case this._btnCraft:
            this.showCraftViewer(oEvent.target.selected);
         default:
            return;
      }
   }
   function validateOrStop()
   {
      if(this._bIsLooping)
      {
         this.api.network.Exchange.stopRepeatCraft();
         return undefined;
      }
      var nResult = this.api.kernel.GameManager.analyseReceipts(this.getTotalCraftInventory(),this._nSkillId,this._nMaxItem);
      if(nResult == undefined && this.isNotForgemagus() && this.api.kernel.OptionsManager.getOption("AskForWrongCraft"))
      {
         this.api.kernel.showMessage(this.api.lang.getText("INFORMATIONS"),this.api.lang.getText("WRONG_CRAFT_CONFIRM"),"CAUTION_YESNO",{name:"confirmWrongCraft",listener:this});
         return undefined;
      }
      this.validCraft();
   }
   function dblClickItem(oEvent)
   {
      var oItem = oEvent.target.contentData;
      if(oItem == undefined)
      {
         return undefined;
      }
      var nQuantity = !Key.isDown(Key.CONTROL) ? 1 : oItem.Quantity;
      if(oEvent.owner == this._cgLocal)
      {
         this.validateDrop("_cgGrid",oItem,nQuantity);
      }
      else if(this.canPlace(oItem))
      {
         this.validateDrop("_cgLocal",oItem,nQuantity);
      }
   }
   function canPlace(oItem)
   {
      if(!this.canUseItemInCraft(oItem))
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("WRONG_ITEM_TYPE"),"ERROR_CHAT");
         return false;
      }
      return this.canDropInGarbage(oItem);
   }
   function dragItem(oEvent)
   {
      this.gapi.removeCursor();
      if(oEvent.target.contentData != undefined && this.isClient)
      {
         this.gapi.setCursor(oEvent.target.contentData);
      }
   }
   function dropItem(oEvent)
   {
      var oItem = this.gapi.getCursor();
      if(oItem == undefined)
      {
         return undefined;
      }
      this.gapi.removeCursor();
      var sTarget = oEvent.target._parent._parent._name;
      var bPlacing = sTarget == "_cgLocal";
      if(oItem.position == (!bPlacing ? -1 : -2) || bPlacing && !this.canPlace(oItem))
      {
         return undefined;
      }
      if(oItem.Quantity > 1)
      {
         var mcPopup = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:1,max:oItem.Quantity,params:{targetType:"item",oItem:oItem,targetGrid:sTarget}});
         mcPopup.addEventListener("validate",this);
         return undefined;
      }
      this.validateDrop(sTarget,oItem,1);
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
      if(this._bIsLooping)
      {
         return undefined;
      }
      switch(oEvent.params.targetType)
      {
         case "item":
            this.validateDrop(oEvent.params.targetGrid,oEvent.params.oItem,oEvent.value);
            return;
         case "kama":
            this.api.network.Exchange.movementPayKama(this._nAskedPayment,oEvent.value);
            return;
         case "repeat":
            this.api.network.Exchange.setQuantity(Math.max(1,Number(oEvent.value)));
         default:
            return;
      }
   }
   function yes()
   {
      this.validCraft();
   }
}
