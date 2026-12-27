// Achat dans un hôtel de vente, fenêtre de Dofus Retro (EMU129-142)
class dofus.graphics.gapi.ui.BigStoreBuy extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnClose;
   var _btnClose2;
   var _btnGrid;
   var _btnList;
   var _btnSearch;
   var _btnSwitchToSell;
   var _btnTypes;
   var _cbTypes;
   var _cgItems;
   var _itvItemViewer;
   var _lblItems;
   var _lblItemsCount;
   var _lblKamas;
   var _lblKamasValue;
   var _lblNoItem;
   var _lblPrices;
   var _lblTypes;
   var _lstItems;
   var _mcArrowAnim;
   var _mcBottomArrow;
   var _mcLeft2Arrow;
   var _mcLeftArrow;
   var _mcPricesGrid;
   var _nLastBoughtID;
   var _nLastBoughtIndex;
   var _nLastBoughtPrice;
   var _oData;
   var _oSelectedItem;
   var _sDefaultSearch = "";
   var _winBackground;
   var addToQueue;
   var api;
   var gapi;
   static var CLASS_NAME = "BigStoreBuy";
   // Aide affichée à la place de l'objet
   static var STEP_TYPE = 0;
   static var STEP_ITEM = 1;
   static var STEP_PRICE = 2;
   static var STEP_EMPTY = 3;
   static var STEP_NONE = 4;
   static var HELP_Y = 151;
   static var HELP_TYPE_Y = 101;
   // Après un achat, le même lot reste choisi tant que son prix n'augmente pas de plus de 50 % ; sous 3 000 kamas,
   // l'écart est ignoré
   static var SIMILAR_PRICE_FROM = 3000;
   static var SIMILAR_PRICE_RATIO = 1.5;
   function BigStoreBuy()
   {
      super();
   }
   function set data(oData)
   {
      this._oData = oData;
   }
   function set defaultSearch(sText)
   {
      this._sDefaultSearch = sText;
   }
   function get previousBoughtID()
   {
      return this._nLastBoughtID;
   }
   function get previousBoughtIndex()
   {
      return this._nLastBoughtIndex;
   }
   function isSimilarToPreviousBought(oLine)
   {
      if(oLine.id != this._nLastBoughtID)
      {
         return false;
      }
      var nPrice = oLine["priceSet" + this._nLastBoughtIndex];
      if(nPrice == undefined || _global.isNaN(nPrice))
      {
         return false;
      }
      return nPrice < SIMILAR_PRICE_FROM || nPrice <= this._nLastBoughtPrice * SIMILAR_PRICE_RATIO;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function callClose()
   {
      this.gapi.hideTooltip();
      this.api.network.Exchange.leave();
      return true;
   }
   function createChildren()
   {
      this.showStep(STEP_NONE);
      this._mcArrowAnim._visible = false;
      this._mcArrowAnim.stop();
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.initData});
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnClose2.addEventListener("click",this);
      this._btnSearch.addEventListener("click",this);
      this._btnSwitchToSell.addEventListener("click",this);
      this._btnList.addEventListener("click",this);
      this._btnGrid.addEventListener("click",this);
      this._btnTypes.addEventListener("over",this);
      this._btnTypes.addEventListener("out",this);
      this._cbTypes.addEventListener("itemSelected",this);
      this._lstItems.addEventListener("itemSelected",this);
      this._cgItems.addEventListener("selectItem",this);
      this._cgItems.addEventListener("overItem",this);
      this._cgItems.addEventListener("outItem",this);
      this._oData.addEventListener("modelChanged",this);
      this._oData.addEventListener("modelChanged2",this);
      this.api.datacenter.Player.addEventListener("kamaChanged",this);
   }
   function initTexts()
   {
      this._winBackground.title = this.api.lang.getText("BIGSTORE") + " (" + this.api.lang.getText("BIGSTORE_MAX_LEVEL") + " : " + this._oData.maxLevel + ")";
      this._lblItems.text = this.api.lang.getText("BIGSTORE_ITEM_LIST");
      this._lblTypes.text = this.api.lang.getText("ITEM_TYPE");
      this._lblKamas.text = this.api.lang.getText("WALLET") + " :";
      this._btnClose2.label = this.api.lang.getText("CLOSE");
      this._btnSearch.label = this.api.lang.getText("SEARCH");
      this._btnSwitchToSell.label = this.api.lang.getText("BIGSTORE_MODE_SELL");
   }
   function initData()
   {
      this.kamaChanged({value:this.api.datacenter.Player.Kama});
      this.showAsGrid(this.api.kernel.OptionsManager.getOption("DisplayBigStoreAsGrid"));
      var eaTypes = new ank.utils.ExtendedArray();
      var i = 0;
      while(i < this._oData.types.length)
      {
         var nType = Number(this._oData.types[i]);
         eaTypes.push({label:this.api.lang.getItemTypeText(nType).n,id:nType});
         i = i + 1;
      }
      eaTypes.sortOn("label");
      this._cbTypes.dataProvider = eaTypes;
      if(eaTypes.length == 0)
      {
         this.showStep(STEP_TYPE);
         return undefined;
      }
      this._cbTypes.selectedIndex = 0;
      this.openType(eaTypes[0].id);
   }
   function openType(nType)
   {
      this.clearItem();
      this.api.network.Exchange.bigStoreType(nType);
   }
   function clearItem()
   {
      this._oSelectedItem = undefined;
      this._lstItems.selectedIndex = -1;
      this._mcPricesGrid.showItem(undefined);
      this._lblPrices.text = "";
   }
   function showAsGrid(bGrid)
   {
      this._btnList.selected = !bGrid;
      this._btnGrid.selected = bGrid;
      this._lstItems._visible = !bGrid;
      this._cgItems._visible = bGrid;
   }
   function showArrow(mcArrow, bShow)
   {
      mcArrow._visible = bShow;
      if(bShow)
      {
         mcArrow.play();
      }
      else
      {
         mcArrow.stop();
      }
   }
   // Guide le joueur : le type, puis l'objet, puis le prix
   function showStep(nStep)
   {
      this.showArrow(this._mcLeftArrow,nStep == STEP_TYPE);
      this.showArrow(this._mcLeft2Arrow,nStep == STEP_ITEM);
      this.showArrow(this._mcBottomArrow,nStep == STEP_PRICE);
      this._itvItemViewer._visible = nStep == STEP_NONE && this._oSelectedItem != undefined;
      this._lblNoItem._y = nStep != STEP_TYPE ? HELP_Y : HELP_TYPE_Y;
      if(this._lblNoItem.text == undefined)
      {
         return undefined;
      }
      var aHelps = ["BIGSTORE_HELP_SELECT_TYPE","BIGSTORE_HELP_SELECT_ITEM","BIGSTORE_HELP_SELECT_PRICE","NO_INVENTORY_SEARCH_RESULT"];
      this._lblNoItem.text = nStep != STEP_NONE ? this.api.lang.getText(aHelps[nStep]) : "";
   }
   // Objet choisi dans la liste : ses effets possibles, puis ses lots
   function selectListedItem(oItem)
   {
      if(oItem.unicID != this._oSelectedItem.unicID)
      {
         this._lblPrices.text = "";
         this._mcPricesGrid.showItem(oItem);
         this.api.network.Exchange.getItemMiddlePriceInBigStore(oItem.unicID);
      }
      this._oSelectedItem = oItem;
      this.showItemDetails(oItem,true);
   }
   function showItemDetails(oItem, bBaseEffects)
   {
      this._itvItemViewer.showBaseEffects = bBaseEffects;
      this._itvItemViewer.itemData = oItem;
      this.showStep(STEP_NONE);
   }
   // Ligne choisie dans la grille des prix : l'objet tel qu'il est vendu
   function showLineItem(oItem)
   {
      this.showItemDetails(oItem,false);
   }
   function askBuy(oItem, nQuantityIndex, nPrice)
   {
      if(oItem == undefined || nQuantityIndex == undefined || _global.isNaN(nPrice))
      {
         return undefined;
      }
      if(nPrice > this.api.datacenter.Player.Kama)
      {
         this.gapi.loadUIComponent("AskOk","AskOkNotRich",{title:this.api.lang.getText("ERROR_WORD"),text:this.api.lang.getText("NOT_ENOUGH_RICH")});
         return undefined;
      }
      var sLot = "x" + this._oData["quantity" + nQuantityIndex] + " " + oItem.name;
      var sPrice = dofus.graphics.gapi.ui.bigstore.BigStoreTexts.formatKamas(this.api,nPrice);
      var mcAsk = this.gapi.loadUIComponent("AskYesNo","AskYesNoBuy",{title:this.api.lang.getText("BIGSTORE"),text:this.api.lang.getText("DO_U_BUY_ITEM_BIGSTORE",[sLot,sPrice]),params:{id:oItem.ID,unicID:oItem.unicID,quantityIndex:nQuantityIndex,price:nPrice}});
      mcAsk.addEventListener("yes",this);
   }
   function setType(nType)
   {
      var eaTypes = this._cbTypes.dataProvider;
      var i = 0;
      while(i < eaTypes.length)
      {
         if(eaTypes[i].id == nType)
         {
            this._cbTypes.selectedIndex = i;
            return undefined;
         }
         i = i + 1;
      }
   }
   // Les lots de cet objet viennent d'arriver, demandés ici ou par la recherche
   function setItem(nUnicID)
   {
      var eaItems = this._lstItems.dataProvider;
      var i = 0;
      while(i < eaItems.length)
      {
         if(eaItems[i].unicID == nUnicID)
         {
            if(this._lstItems.selectedIndex != i)
            {
               this._lstItems.selectedIndex = i;
               this._lstItems.setVPosition(i);
            }
            if(this._cgItems.selectedIndex != i)
            {
               this._cgItems.setVPosition(Math.floor(i / this._cgItems.visibleColumnCount));
               this._cgItems.selectedIndex = i;
            }
            this._oSelectedItem = eaItems[i];
            this.showItemDetails(eaItems[i],true);
            return true;
         }
         i = i + 1;
      }
      return false;
   }
   function setMiddlePrice(nUnicID, nPrice)
   {
      if(this._oSelectedItem == undefined || nUnicID == this._oSelectedItem.unicID)
      {
         this._lblPrices.text = dofus.graphics.gapi.ui.bigstore.BigStoreTexts.getMiddlePrice(this.api,nPrice);
      }
   }
   function onSearchResult(bSuccess)
   {
      if(bSuccess)
      {
         this.api.ui.unloadUIComponent("BigStoreSearch");
         return undefined;
      }
      this.api.kernel.showMessage(this.api.lang.getText("BIGSTORE"),this.api.lang.getText("ITEM_NOT_IN_BIGSTORE"),"ERROR_BOX");
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnList:
         case this._btnGrid:
            var bGrid = oEvent.target == this._btnGrid;
            this.showAsGrid(bGrid);
            this.api.kernel.OptionsManager.setOption("DisplayBigStoreAsGrid",bGrid);
            break;
         case this._btnClose:
         case this._btnClose2:
            this.callClose();
            break;
         case this._btnSearch:
            this.api.ui.loadUIComponent("BigStoreSearch","BigStoreSearch",{types:this._oData.types,maxLevel:this._oData.maxLevel,defaultSearch:this._sDefaultSearch,oParent:this});
            break;
         case this._btnSwitchToSell:
            this.api.network.Exchange.request(10,this._oData.npcID);
         default:
            return;
      }
   }
   function itemSelected(oEvent)
   {
      if(oEvent.target == this._cbTypes)
      {
         this.openType(this._cbTypes.selectedItem.id);
         return undefined;
      }
      this.chooseItem(oEvent.row.item);
   }
   function selectItem(oEvent)
   {
      if(oEvent.target.contentData == undefined)
      {
         this.clearItem();
         this.showStep(STEP_ITEM);
         return undefined;
      }
      this.chooseItem(oEvent.target.contentData);
   }
   function chooseItem(oItem)
   {
      if(Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY))
      {
         this.api.kernel.GameManager.insertItemInChat(oItem);
         return undefined;
      }
      this.selectListedItem(oItem);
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
   function modelChanged(oEvent)
   {
      // La liste montrée est une copie triée : les objets vendus ou ajoutés depuis doivent la refaire
      this._oData.inventory.addEventListener("modelChanged",this);
      var eaItems = new ank.utils.ExtendedArray();
      var i = 0;
      while(i < this._oData.inventory.length)
      {
         eaItems.push(this._oData.inventory[i]);
         i = i + 1;
      }
      eaItems.sortOn(["_itemLevel","_itemName"],Array.NUMERIC | Array.CASEINSENSITIVE);
      this._lstItems.dataProvider = eaItems;
      this._cgItems.dataProvider = eaItems;
      if(eaItems.length == 0)
      {
         this._lblItemsCount.text = this.api.lang.getText("NO_BIGSTORE_RESULT");
         this.showStep(STEP_EMPTY);
         return undefined;
      }
      this._lblItemsCount.text = eaItems.length + " " + ank.utils.PatternDecoder.combine(this.api.lang.getText("OBJECTS"),"m",eaItems.length < 2);
      if(this._oSelectedItem == undefined)
      {
         this.showStep(STEP_ITEM);
      }
      else if(!this.setItem(this._oSelectedItem.unicID))
      {
         this.clearItem();
         this.showStep(STEP_ITEM);
      }
   }
   function modelChanged2(oEvent)
   {
      if(this._oData.inventory2.length == 0)
      {
         this._oSelectedItem = undefined;
         this.showStep(this._oData.inventory.length != 0 ? STEP_ITEM : STEP_EMPTY);
      }
   }
   function yes(oEvent)
   {
      var oParams = oEvent.target.params;
      this._nLastBoughtID = oParams.id;
      this._nLastBoughtIndex = oParams.quantityIndex;
      this._nLastBoughtPrice = oParams.price;
      this.api.network.Exchange.bigStoreBuy(oParams.id,oParams.quantityIndex,oParams.price);
      this.api.network.Exchange.getItemMiddlePriceInBigStore(oParams.unicID);
   }
   function kamaChanged(oEvent)
   {
      this._lblKamasValue.text = dofus.graphics.gapi.ui.bigstore.BigStoreTexts.formatKamas(this.api,oEvent.value);
   }
   function over(oEvent)
   {
      this.gapi.showTooltip(dofus.graphics.gapi.ui.bigstore.BigStoreTexts.getRules(this.api,this._oData),oEvent.target,20);
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
}
