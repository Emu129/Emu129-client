// Concasseur de Munster de Dofus Retro (EMU129-143) : on y dépose des équipements, ils sont brisés d'un coup en runes.
// Tout se prépare dans la fenêtre ; le serveur ne reçoit que la liste des objets à briser.
class dofus.graphics.gapi.ui.Decraft extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnClose;
   var _btnRecycle;
   var _cgDistant;
   var _cgGrid;
   var _eaBag;
   var _eaToCrush;
   var _itvItemViewer;
   var _ivInventoryViewer;
   var _lblNbItemsToDestroy;
   var _lblNewObject;
   var _lblSkill;
   var _mcFiligrane;
   var _nMaxItem;
   var _nSkillId;
   var _winInventory;
   var _winInventory2;
   var _winItemViewer;
   var addToQueue;
   var api;
   var gapi;
   static var CLASS_NAME = "Decraft";
   function Decraft()
   {
      super();
   }
   function set maxItem(nMaxItem)
   {
      this._nMaxItem = Number(nMaxItem);
   }
   function set skillId(nSkillId)
   {
      this._nSkillId = Number(nSkillId);
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function destroy()
   {
      this.api.datacenter.Player.Inventory.removeEventListener("modelChanged",this);
      this.gapi.hideTooltip();
   }
   function callClose()
   {
      this.api.network.Exchange.leave();
      return true;
   }
   function createChildren()
   {
      this.hideItemViewer(true);
      this.addToQueue({object:this,method:this.initData});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnRecycle.addEventListener("click",this);
      this._ivInventoryViewer.addEventListener("selectedItem",this);
      this._ivInventoryViewer.addEventListener("dblClickItem",this);
      this._ivInventoryViewer.addEventListener("dropItem",this);
      this._cgGrid.multipleSelection = true;
      this._cgGrid.addEventListener("selectItem",this);
      this._cgGrid.addEventListener("dblClickItem",this);
      this._cgGrid.addEventListener("dragItem",this);
      this._cgGrid.addEventListener("dropItem",this);
      this.addItemTooltips(this._cgGrid);
      this.addItemTooltips(this._cgDistant);
      this._cgDistant.addEventListener("selectItem",this);
      this.api.datacenter.Exchange.distantGarbage.addEventListener("modelChanged",this);
      this.api.datacenter.Player.Inventory.addEventListener("modelChanged",this);
      this.api.kernel.KeyManager.addShortcutsListener("onShortcut",this);
   }
   function addItemTooltips(cgItems)
   {
      cgItems.addEventListener("overItem",this);
      cgItems.addEventListener("outItem",this);
   }
   function initTexts()
   {
      this._winInventory.title = this.api.datacenter.Player.data.name;
      this._winInventory2.title = this.api.lang.getText("MUNSTER_CRUSHER");
      this._btnRecycle.label = this.api.lang.getText("VALIDATE");
      this._lblSkill.text = this.api.lang.getText("SKILL") + " : " + this.api.lang.getSkillText(this._nSkillId).d;
      this._lblNewObject.text = this.api.lang.getText("CRAFTED_ITEM");
   }
   function initData()
   {
      this._ivInventoryViewer.showKamas = false;
      this._mcFiligrane._visible = false;
      this._eaToCrush = new ank.utils.ExtendedArray();
      this._cgGrid.dataProvider = this._eaToCrush;
      this.refillBag();
      // Le filtre a été choisi avant que le sac soit rempli : sans cela, la fenêtre s'ouvre sur les ressources, donc vide
      this._ivInventoryViewer.setFilter(dofus.graphics.gapi.controls.InventoryViewer.FILTER_ID_EQUIPEMENT);
      this.showCount();
   }
   // Le sac que montre la fenêtre : les objets que l'on peut briser, moins ceux qui sont déjà posés
   function refillBag()
   {
      this._eaBag = new ank.utils.ExtendedArray();
      var eaInventory = this.api.datacenter.Player.Inventory;
      var i = 0;
      while(i < eaInventory.length)
      {
         if(this.isCrushable(eaInventory[i]))
         {
            this._eaBag.push(eaInventory[i].clone());
         }
         i = i + 1;
      }
      this._ivInventoryViewer.dataProvider = this._eaBag;
   }
   // Ni équipé, ni mis en favori, ni d'apparat
   function isCrushable(oItem)
   {
      return oItem.position == -1 && !oItem.isLock && dofus.graphics.gapi.controls.inventory.ItemFilter.getCategory(oItem) == dofus.graphics.gapi.controls.inventory.ItemFilter.EQUIPMENT;
   }
   function showCount()
   {
      this._lblNbItemsToDestroy.text = this.api.lang.getText("MUNSTER_CRUSHER_CONTENT",[this._eaToCrush.length,this._nMaxItem]);
      this._btnRecycle.enabled = this._eaToCrush.length > 0;
   }
   function crush()
   {
      if(this._eaToCrush.length == 0)
      {
         return undefined;
      }
      var aMovements = new Array();
      var i = 0;
      while(i < this._eaToCrush.length)
      {
         aMovements.push({Add:true,ID:this._eaToCrush[i].ID,Quantity:this._eaToCrush[i].Quantity});
         i = i + 1;
      }
      this.api.datacenter.Exchange.clearDistantGarbage();
      this.api.network.Exchange.movementItems(aMovements);
      this.api.network.Exchange.ready();
      this._eaToCrush.removeAll();
      this.showCount();
   }
   function hideItemViewer(bHide)
   {
      this._itvItemViewer._visible = !bHide;
      this._winItemViewer._visible = !bHide;
   }
   function showItem(oItem)
   {
      if(oItem != undefined && Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY))
      {
         this.api.kernel.GameManager.insertItemInChat(oItem);
         return undefined;
      }
      this.hideItemViewer(oItem == undefined);
      this._itvItemViewer.itemData = oItem;
   }
   // Passe nQuantity objets du sac au concasseur, ou l'inverse
   function moveItem(oItem, bToCrusher, nQuantity)
   {
      var eaFrom = !bToCrusher ? this._eaToCrush : this._eaBag;
      var eaTo = !bToCrusher ? this._eaBag : this._eaToCrush;
      var oSource = eaFrom.findFirstItem("ID",oItem.ID);
      var oDestination = eaTo.findFirstItem("ID",oItem.ID);
      var nMoved = Math.min(Number(nQuantity),oSource.item.Quantity);
      if(oSource.index == -1 || _global.isNaN(nMoved) || nMoved < 1)
      {
         return undefined;
      }
      if(oDestination.index != -1)
      {
         oDestination.item.Quantity += nMoved;
         eaTo.updateItem(oDestination.index,oDestination.item);
      }
      else
      {
         if(bToCrusher && !(eaTo.length < this._nMaxItem))
         {
            return undefined;
         }
         eaTo.push(new dofus.datacenter.Item(oItem.ID,oItem.unicID,nMoved,!bToCrusher ? -1 : -2,oItem.compressedEffects));
      }
      if(oSource.item.Quantity == nMoved)
      {
         eaFrom.removeItems(oSource.index,1);
      }
      else
      {
         oSource.item.Quantity -= nMoved;
         eaFrom.updateItem(oSource.index,oSource.item);
      }
      this.showCount();
   }
   function modelChanged(oEvent)
   {
      if(oEvent.target == this.api.datacenter.Player.Inventory)
      {
         this.inventoryChanged();
         return undefined;
      }
      this._cgDistant.dataProvider = this.api.datacenter.Exchange.distantGarbage;
   }
   // Le sac a changé : tant que rien n'est posé, la fenêtre le remontre
   function inventoryChanged()
   {
      if(this._eaToCrush.length == 0)
      {
         this.refillBag();
      }
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnRecycle:
            this.crush();
            break;
         case this._btnClose:
            this.callClose();
         default:
            return;
      }
   }
   function onShortcut(sShortcut)
   {
      if(sShortcut != "MERGE_RUNE" || this.gapi.getUIComponent("PopupQuantity") != undefined)
      {
         return true;
      }
      this.crush();
      return false;
   }
   function dblClickItem(oEvent)
   {
      var bToCrusher = oEvent.target == this._ivInventoryViewer;
      var oItem = !bToCrusher ? oEvent.target.contentData : oEvent.item;
      if(oItem == undefined)
      {
         return undefined;
      }
      var bWholeStack = Key.isDown(Key.CONTROL);
      if(bWholeStack && oEvent.targets.length > 1)
      {
         var i = 0;
         while(i < oEvent.targets.length)
         {
            this.moveItem(oEvent.targets[i],bToCrusher,oEvent.targets[i].Quantity);
            i = i + 1;
         }
         return undefined;
      }
      this.moveItem(oItem,bToCrusher,!bWholeStack ? 1 : oItem.Quantity);
   }
   function dragItem(oEvent)
   {
      if(oEvent.target.contentData == undefined)
      {
         return undefined;
      }
      this.gapi.removeCursor();
      this.gapi.setCursor(oEvent.target.contentData);
   }
   function dropItem(oEvent)
   {
      if(oEvent.target == this._ivInventoryViewer)
      {
         this.moveItem(oEvent.item,false,oEvent.quantity);
         return undefined;
      }
      var oItem = this.gapi.getCursor();
      if(oItem == undefined)
      {
         return undefined;
      }
      this.gapi.removeCursor();
      if(oItem.Quantity > 1)
      {
         var mcPopup = this.gapi.loadUIComponent("PopupQuantity","PopupQuantity",{value:1,max:oItem.Quantity,params:{targetType:"item",oItem:oItem}});
         mcPopup.addEventListener("validate",this);
         return undefined;
      }
      this.moveItem(oItem,true,1);
   }
   function validate(oEvent)
   {
      if(oEvent.params.targetType == "item")
      {
         this.moveItem(oEvent.params.oItem,true,oEvent.value);
      }
   }
   function selectedItem(oEvent)
   {
      this.showItem(oEvent.item);
   }
   function selectItem(oEvent)
   {
      this.showItem(oEvent.target.contentData);
   }
   function overItem(oEvent)
   {
      var oItem = oEvent.target.contentData;
      if(oItem != undefined)
      {
         this.gapi.showTooltip(oItem.name,oEvent.target,-20,undefined,oItem.style + "ToolTip");
      }
   }
   function outItem(oEvent)
   {
      this.gapi.hideTooltip();
   }
}
