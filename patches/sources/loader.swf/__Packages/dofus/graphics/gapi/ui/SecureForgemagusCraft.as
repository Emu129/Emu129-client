// La forgemagie pour un client (EMU129-156), dans la fenêtre de Dofus Retro : le client remplit le sac d'objets et de
// runes, fixe son paiement et valide ; l'artisan pose alors un objet et des runes de ce sac et les fusionne, une fois ou
// à la suite. Le serveur envoie l'état complet du sac et de l'établi à chaque changement ; la fenêtre ne fait que le
// montrer.
class dofus.graphics.gapi.ui.SecureForgemagusCraft extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _bIsLooping;
   var _bLocked;
   var _btnClose;
   var _btnLoop;
   var _btnOneShot;
   var _btnPayKama;
   var _btnValidate;
   var _cgCoop;
   var _cgGrid;
   var _ctrItem;
   var _ctrRune;
   var _ctrSignature;
   var _eaBag;
   var _eaInventory;
   var _itvItemViewer;
   var _lblItemTitle;
   var _lblPay;
   var _lblPayKama;
   var _lblRuneTitle;
   var _lblSignatureTitle;
   var _lblSkill;
   var _nForgeableType;
   var _nForgedID;
   var _nJobLevel;
   var _nRuneID;
   var _nRunes;
   var _nSkillId;
   var _oBag;
   var _sDragSource;
   var _winCoopInventory;
   var _winForge;
   var _winInventory;
   var _winItemViewer;
   var addToQueue;
   var api;
   var createEmptyMovieClip;
   var gapi;
   var getNextHighestDepth;
   var setMovieClipTransform;
   static var CLASS_NAME = "SecureForgemagusCraft";
   static var CLOSED_COLOR = {ra:70,rb:0,ga:70,gb:0,ba:70,bb:0};
   static var OPEN_COLOR = {ra:100,rb:0,ga:100,gb:0,ba:100,bb:0};
   static var SIGNATURE_RUNE = 7508;
   static var SIGNATURE_LEVEL = 100;
   var _bSigned = false;
   var _nKamaPayment = 0;
   function SecureForgemagusCraft()
   {
      super();
   }
   function set jobLevel(nJobLevel)
   {
      this._nJobLevel = Number(nJobLevel);
   }
   function set skillId(nSkillId)
   {
      this._nSkillId = Number(nSkillId);
      this._nForgeableType = _global.API.lang.getSkillForgemagus(this._nSkillId);
   }
   function get isClient()
   {
      return this.api.datacenter.Basics.aks_exchange_echangeType == 13;
   }
   // Vrai pour celui des deux à qui c'est le tour : le client remplit le sac, puis l'artisan travaille
   function get canMoveItems()
   {
      return this._bLocked != this.isClient && !this._bIsLooping;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
      this.api.datacenter.Basics.aks_exchange_isForgemagus = true;
   }
   function destroy()
   {
      this._eaInventory.removeEventListener("modelChanged",this);
      this._oBag.destroy();
      this.gapi.hideTooltip();
      this.api.datacenter.Basics.aks_exchange_isForgemagus = false;
   }
   function callClose()
   {
      this.api.network.Exchange.leave();
      return true;
   }
   function createChildren()
   {
      this._bLocked = false;
      this._bIsLooping = false;
      this._eaBag = new ank.utils.ExtendedArray();
      // L'artisan n'apporte que ses runes de signature, rangées avec les ressources
      this._oBag = new dofus.graphics.gapi.ui.craft.CraftBag(this,this.api,CLASS_NAME,!this.isClient ? "_btnFilterRessoureces" : "_btnFilterRunes");
      this.createPayButton();
      this.hideItemViewer(true);
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.initData});
   }
   // Champ de kamas du client : un clic demande la somme
   function createPayButton()
   {
      this._btnPayKama = this.createEmptyMovieClip("_btnPayKama",this.getNextHighestDepth());
      this._btnPayKama.beginFill(16777215,18);
      this._btnPayKama.moveTo(this._lblPayKama._x,this._lblPayKama._y - 1);
      this._btnPayKama.lineTo(this._lblPayKama._x + 137,this._lblPayKama._y - 1);
      this._btnPayKama.lineTo(this._lblPayKama._x + 137,this._lblPayKama._y + 17);
      this._btnPayKama.lineTo(this._lblPayKama._x,this._lblPayKama._y + 17);
      this._btnPayKama.endFill();
      this._btnPayKama.onRelease = function()
      {
         this._parent.askKamas();
      };
   }
   function addListeners()
   {
      this._oBag.addListeners();
      this.listenToGrid(this._cgGrid);
      this.listenToGrid(this._cgCoop);
      this.listenToContainer(this._ctrItem);
      this.listenToContainer(this._ctrRune);
      this.listenToContainer(this._ctrSignature);
      this._btnClose.addEventListener("click",this);
      this._btnValidate.addEventListener("click",this);
      this._btnOneShot.addEventListener("click",this);
      this._btnLoop.addEventListener("click",this);
      this.api.datacenter.Exchange.addEventListener("payKamaChange",this);
      this.api.kernel.KeyManager.addShortcutsListener("onShortcut",this);
   }
   function listenToGrid(cgItems)
   {
      this._oBag.addItemTooltips(cgItems);
      cgItems.addEventListener("selectItem",this);
      cgItems.addEventListener("dblClickItem",this);
      cgItems.addEventListener("dragItem",this);
      cgItems.addEventListener("dropItem",this);
   }
   function listenToContainer(ctrItem)
   {
      ctrItem.addEventListener("click",this);
      ctrItem.addEventListener("dblClick",this);
      ctrItem.addEventListener("drag",this);
      ctrItem.addEventListener("drop",this);
      ctrItem.addEventListener("over",this);
      ctrItem.addEventListener("out",this);
   }
   function initTexts()
   {
      this._winInventory.title = this.api.datacenter.Player.data.name;
      this._winCoopInventory.title = this.api.lang.getText("SHARED_CRAFT_BAG");
      this._lblSkill.text = this.api.lang.getText("SKILL") + " : " + this.api.lang.getSkillText(this._nSkillId).d + " (" + this.api.lang.getText("LEVEL") + " : " + this._nJobLevel + ")";
      this._lblItemTitle.text = this.api.lang.getText("FM_CRAFT_ITEM");
      this._lblRuneTitle.text = this.api.lang.getText("FM_CRAFT_RUNE");
      this._lblSignatureTitle.text = this.api.lang.getText("FM_CRAFT_SIGNATURE");
      this._lblPay.text = this.api.lang.getText("PAY");
      this._btnOneShot.label = this.api.lang.getText("APPLY_ONE_RUNE");
      this.showPayment();
      this.showTurn();
   }
   function initData()
   {
      this._eaInventory = this.api.datacenter.Player.Inventory;
      this._eaInventory.addEventListener("modelChanged",this);
      this.updateData();
   }
   function modelChanged()
   {
      this.updateData();
      this.showSignature();
   }
   // --- Ce qu'envoie le serveur : validé|sac|objet;rune;nombre de runes
   function onForgeChange(sState)
   {
      var aState = sState.split("|");
      var aItems = aState[1].split(";");
      var aBench = aState[2].split(";");
      this._bLocked = aState[0] == "1";
      this._eaBag = new ank.utils.ExtendedArray();
      var i = 0;
      while(i < aItems.length)
      {
         if(aItems[i].length > 0)
         {
            this._eaBag.push(this.api.kernel.CharactersManager.getItemObjectFromData(aItems[i]));
         }
         i = i + 1;
      }
      this._nForgedID = Number(aBench[0]);
      this._nRuneID = Number(aBench[1]);
      this._nRunes = Number(aBench[2]);
      this.updateData();
      this.showBench();
      this.showTurn();
   }
   function onMarkChange(bSigned)
   {
      this._bSigned = bSigned;
      this.showSignature();
   }
   function onCraftLoopStart()
   {
      this.setLooping(true);
   }
   function onCraftLoopEnd()
   {
      this.setLooping(false);
   }
   function onCraftLoop(nDone)
   {
   }
   function onQuantityChange(nQuantity)
   {
   }
   // Appelée après chaque fabrication ; ici, l'objet et les runes restent en place
   function reset()
   {
   }
   function setLooping(bLooping)
   {
      this._bIsLooping = bLooping;
      this.showTurn();
   }
   // --- L'affichage
   // Le sac du joueur, sans ce que le client a déjà confié à l'artisan
   function updateData()
   {
      var eaLeft = new ank.utils.ExtendedArray();
      var i = 0;
      while(i < this._eaInventory.length)
      {
         var oItem = this._eaInventory[i];
         var nLeft = oItem.Quantity - (!this.isClient ? 0 : this.quantityInBag(oItem.ID));
         if(nLeft == oItem.Quantity)
         {
            eaLeft.push(oItem);
         }
         else if(nLeft > 0)
         {
            eaLeft.push(this.copyItem(oItem,nLeft));
         }
         i = i + 1;
      }
      this._cgGrid.dataProvider = this._oBag.filter(eaLeft);
      var eaBag = new ank.utils.ExtendedArray();
      i = 0;
      while(i < this._eaBag.length)
      {
         var oBagItem = this._eaBag[i];
         var nWaiting = oBagItem.Quantity - this.quantityOnBench(oBagItem.ID);
         if(nWaiting > 0)
         {
            eaBag.push(this.copyItem(oBagItem,nWaiting));
         }
         i = i + 1;
      }
      this._cgCoop.dataProvider = eaBag;
   }
   function copyItem(oItem, nQuantity)
   {
      return new dofus.datacenter.Item(oItem.ID,oItem.unicID,nQuantity,-1,oItem.compressedEffects);
   }
   function quantityInBag(nID)
   {
      var oFound = this._eaBag.findFirstItem("ID",nID);
      return oFound.index != -1 ? oFound.item.Quantity : 0;
   }
   function quantityOnBench(nID)
   {
      if(nID == this._nForgedID)
      {
         return 1;
      }
      return nID != this._nRuneID ? 0 : this._nRunes;
   }
   function showBench()
   {
      var oForged = this.benchItem(this._nForgedID,1);
      this._ctrItem.contentData = oForged;
      this._ctrRune.contentData = this.benchItem(this._nRuneID,this._nRunes);
      if(oForged != undefined)
      {
         this.showItem(oForged);
      }
   }
   function benchItem(nID, nQuantity)
   {
      var oFound = this._eaBag.findFirstItem("ID",nID);
      return oFound.index != -1 ? this.copyItem(oFound.item,nQuantity) : undefined;
   }
   function showSignature()
   {
      if(!this._bSigned)
      {
         this._ctrSignature.contentData = undefined;
         return undefined;
      }
      this._ctrSignature.contentData = new dofus.datacenter.Item(0,SIGNATURE_RUNE,1);
   }
   // Ce qui est à portée du joueur reste clair ; le reste est assombri
   function showTurn()
   {
      var bClient = this.isClient;
      var bWorking = !bClient && this._bLocked;
      this._btnValidate.label = this.api.lang.getText(bClient && !this._bLocked ? "VALIDATE" : "TERMINATE_WORD");
      this._btnValidate.enabled = bClient || this._bLocked;
      this._btnOneShot.enabled = bWorking && !this._bIsLooping;
      this._btnLoop.enabled = bWorking;
      this._btnLoop.label = this.api.lang.getText(!this._bIsLooping ? "APPLY_MULTIPLE_RUNES" : "STOP_WORD");
      this._btnPayKama._visible = bClient && !this._bLocked;
      this.colorAll([this._winInventory,this._cgGrid,this._winCoopInventory,this._cgCoop],bClient != this._bLocked);
      this.colorAll([this._winForge,this._ctrItem,this._ctrRune,this._ctrSignature],this._bLocked);
   }
   function colorAll(aClips, bOpen)
   {
      var i = 0;
      while(i < aClips.length)
      {
         this.setMovieClipTransform(aClips[i],!bOpen ? CLOSED_COLOR : OPEN_COLOR);
         i = i + 1;
      }
   }
   function showItem(oItem)
   {
      this.hideItemViewer(false);
      this._itvItemViewer.itemData = oItem;
   }
   function hideItemViewer(bHide)
   {
      this._itvItemViewer._visible = !bHide;
      this._winItemViewer._visible = !bHide;
   }
   // --- Le paiement
   function askKamas()
   {
      var mcPopup = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:this._nKamaPayment,min:0,max:this.api.datacenter.Player.Kama,params:{targetType:"kama"}});
      mcPopup.addEventListener("validate",this);
   }
   function payKamaChange(oEvent)
   {
      this._nKamaPayment = !_global.isNaN(oEvent.value) ? Number(oEvent.value) : 0;
      this.showPayment();
   }
   function showPayment()
   {
      this._lblPayKama.text = new ank.utils.ExtendedString(this._nKamaPayment).addMiddleChar(this.api.lang.getConfigText("THOUSAND_SEPARATOR"),3);
   }
   // --- Déplacer les objets
   function isSignature(oItem)
   {
      return oItem.unicID == SIGNATURE_RUNE;
   }
   function isRune(oItem)
   {
      var aTypes = dofus.graphics.gapi.ui.ForgemagusCraft.TYPES_ALLOWED_AS_COMPONENT;
      var i = 0;
      while(i < aTypes.length)
      {
         if(aTypes[i] == oItem.type)
         {
            return !this.isSignature(oItem);
         }
         i = i + 1;
      }
      return false;
   }
   function isForgeable(oItem)
   {
      return oItem.type == this._nForgeableType && oItem.enhanceable;
   }
   // Où va un objet sur lequel on double-clique
   function getOppositeOf(sSource, oItem)
   {
      switch(sSource)
      {
         case "_cgGrid":
            return !this.isClient ? "_ctrSignature" : "_cgCoop";
         case "_cgCoop":
            if(this.isClient)
            {
               return "_cgGrid";
            }
            return !this.isRune(oItem) ? "_ctrItem" : "_ctrRune";
         case "_ctrSignature":
            return "_cgGrid";
         default:
            return "_cgCoop";
      }
   }
   function canMove(sSource, sTarget, oItem)
   {
      if(oItem == undefined || !this.canMoveItems || sSource == sTarget)
      {
         return false;
      }
      if(this.isClient)
      {
         if(sSource == "_cgGrid" && sTarget == "_cgCoop")
         {
            if(!this.isRune(oItem) && !this.isForgeable(oItem))
            {
               this.api.kernel.showMessage(undefined,this.api.lang.getText("WRONG_ITEM_TYPE"),"ERROR_CHAT");
               return false;
            }
            return true;
         }
         return sSource == "_cgCoop" && sTarget == "_cgGrid";
      }
      switch(sTarget)
      {
         case "_ctrItem":
            return sSource == "_cgCoop" && this.isForgeable(oItem);
         case "_ctrRune":
            return sSource == "_cgCoop" && this.isRune(oItem);
         case "_ctrSignature":
            return sSource == "_cgGrid" && this.isSignature(oItem) && this.canSign();
         case "_cgCoop":
            return sSource == "_ctrItem" || sSource == "_ctrRune";
         case "_cgGrid":
            return sSource == "_ctrSignature";
         default:
            return false;
      }
   }
   function canSign()
   {
      if(this._nJobLevel < SIGNATURE_LEVEL)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("CRAFT_LEVEL_DOESNT_ALLOW_A_SIGNATURE"),"ERROR_CHAT");
         return false;
      }
      return true;
   }
   function moveItem(sSource, sTarget, oItem, nQuantity)
   {
      nQuantity = Math.min(Number(nQuantity),oItem.Quantity);
      if(_global.isNaN(nQuantity) || nQuantity < 1 || !this.canMoveItems)
      {
         return undefined;
      }
      var oExchange = this.api.network.Exchange;
      if(sSource == "_ctrSignature" || sTarget == "_ctrSignature")
      {
         oExchange.markCraft(sTarget == "_ctrSignature");
      }
      else if(this.isClient)
      {
         oExchange.changeForgeBag(sTarget == "_cgCoop",oItem.ID,nQuantity);
      }
      else
      {
         oExchange.moveOnForge(sTarget != "_cgCoop",oItem.ID,nQuantity);
      }
   }
   function startDrag(sSource, oItem)
   {
      this.gapi.removeCursor();
      if(oItem != undefined && this.canMoveItems)
      {
         this._sDragSource = sSource;
         this.gapi.setCursor(oItem);
      }
   }
   function endDrag(sTarget)
   {
      var oItem = this.gapi.getCursor();
      if(oItem == undefined || oItem.isShortcut)
      {
         return undefined;
      }
      this.gapi.removeCursor();
      if(!this.canMove(this._sDragSource,sTarget,oItem))
      {
         return undefined;
      }
      if(oItem.Quantity > 1 && sTarget != "_ctrItem" && sTarget != "_ctrSignature")
      {
         var mcPopup = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:1,max:oItem.Quantity,params:{targetType:"item",oItem:oItem,source:this._sDragSource,target:sTarget}});
         mcPopup.addEventListener("validate",this);
         return undefined;
      }
      this.moveItem(this._sDragSource,sTarget,oItem,1);
   }
   function moveByDoubleClick(sSource, oItem)
   {
      var sTarget = this.getOppositeOf(sSource,oItem);
      if(this.canMove(sSource,sTarget,oItem))
      {
         this.moveItem(sSource,sTarget,oItem,!Key.isDown(Key.CONTROL) ? 1 : oItem.Quantity);
      }
   }
   function dragItem(oEvent)
   {
      this.startDrag(oEvent.target._parent._parent._name,oEvent.target.contentData);
   }
   function drag(oEvent)
   {
      this.startDrag(oEvent.target._name,oEvent.target.contentData);
   }
   function dropItem(oEvent)
   {
      this.endDrag(oEvent.target._parent._parent._name);
   }
   function drop(oEvent)
   {
      this.endDrag(oEvent.target._name);
   }
   function dblClickItem(oEvent)
   {
      this.moveByDoubleClick(oEvent.owner._name,oEvent.target.contentData);
   }
   function dblClick(oEvent)
   {
      this.moveByDoubleClick(oEvent.target._name,oEvent.target.contentData);
   }
   function selectItem(oEvent)
   {
      var oItem = oEvent.target.contentData;
      if(oItem == undefined)
      {
         this.hideItemViewer(true);
         return undefined;
      }
      if(Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY))
      {
         this.api.kernel.GameManager.insertItemInChat(oItem);
         return undefined;
      }
      this.showItem(oItem);
   }
   function over(oEvent)
   {
      this._oBag.overItem(oEvent);
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
   function validate(oEvent)
   {
      var oParams = oEvent.params;
      if(oParams.targetType == "kama")
      {
         this.api.network.Exchange.movementPayKama(1,Math.max(0,Number(oEvent.value)));
      }
      else if(oParams.targetType == "item")
      {
         this.moveItem(oParams.source,oParams.target,oParams.oItem,oEvent.value);
      }
   }
   // --- Les boutons
   function isBenchReady()
   {
      if(this._ctrItem.contentData == undefined || this._ctrRune.contentData == undefined)
      {
         this.api.kernel.showMessage(this.api.lang.getText("ERROR_WORD"),this.api.lang.getText("FM_ERROR_NO_ITEMS"),"ERROR_BOX");
         return false;
      }
      return true;
   }
   function mergeOnce()
   {
      if(!this.isClient && this.canMoveItems && this.isBenchReady())
      {
         this.api.network.Exchange.ready();
      }
   }
   function mergeAll()
   {
      if(this._bIsLooping || this.isBenchReady())
      {
         this.api.network.Exchange.forgeAll(!this._bIsLooping);
      }
   }
   function onShortcut(sShortcut)
   {
      if(sShortcut != "MERGE_RUNE" || this.gapi.getUIComponent("PopupQuantity") != undefined)
      {
         return true;
      }
      this.mergeOnce();
      return false;
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnClose:
            this.callClose();
            return;
         case this._btnValidate:
            this.api.network.Exchange.lockForgeBag(!this._bLocked);
            return;
         case this._btnOneShot:
            this.mergeOnce();
            return;
         case this._btnLoop:
            this.mergeAll();
            return;
         default:
            this.selectItem(oEvent);
      }
   }
}
