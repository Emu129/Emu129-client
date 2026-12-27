class dofus.graphics.gapi.ui.BigStoreSearch extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _aItems;
   var _aTypes;
   var _btnClose;
   var _btnClose2;
   var _btnView;
   var _lblSearch;
   var _lblSearchCount;
   var _lstItems;
   var _nMaxLevel;
   var _oParent;
   var _tiSearch;
   var _winBackground;
   var addToQueue;
   var api;
   var gapi;
   var unloadThis;
   static var CLASS_NAME = "BigStoreSearch";
   static var MIN_CHARACTERS = 2;
   var _sDefaultText = "";
   function BigStoreSearch()
   {
      super();
   }
   function set types(aTypes)
   {
      this._aTypes = aTypes;
   }
   function set maxLevel(nMaxLevel)
   {
      this._nMaxLevel = nMaxLevel;
   }
   function set defaultSearch(sText)
   {
      this._sDefaultText = sText;
   }
   function set oParent(o)
   {
      this._oParent = o;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function callClose()
   {
      this.gapi.hideTooltip();
      this.unloadThis();
      return true;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initTexts});
      this.generateIndexes();
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnClose2.addEventListener("click",this);
      this._btnView.addEventListener("click",this);
      this._tiSearch.addEventListener("change",this);
      this._lstItems.addEventListener("itemSelected",this);
      this._lstItems.addEventListener("itemdblClick",this);
   }
   function initTexts()
   {
      this._winBackground.title = this.api.lang.getText("BIGSTORE_SEARCH");
      this._lblSearch.text = this.api.lang.getText("BIGSTORE_SEARCH_ITEM_NAME");
      this._btnClose2.label = this.api.lang.getText("CLOSE");
      this._btnView.label = this.api.lang.getText("BIGSTORE_SEARCH_VIEW");
      this._tiSearch.text = this._sDefaultText;
      this._tiSearch.setFocus();
   }
   function generateIndexes()
   {
      var _loc2_ = new Object();
      for(var k in this._aTypes)
      {
         _loc2_[this._aTypes[k]] = true;
      }
      var _loc3_ = this.api.lang.getItemUnics();
      this._aItems = new Array();
      var _loc4_;
      for(var k in _loc3_)
      {
         _loc4_ = _loc3_[k];
         if(!(_loc4_.ep == undefined || _loc4_.ep > this.api.datacenter.Basics.aks_current_regional_version))
         {
            if(_loc2_[_loc4_.t] && (_loc4_.h != true && _loc4_.l <= this._nMaxLevel))
            {
               this._aItems.push({id:k,name:dofus.utils.TextSearch.normalize(_loc4_.n)});
            }
         }
      }
   }
   // Objets dont le nom contient tous les mots tapés, sans tenir compte des accents (Dofus Retro, EMU129-142)
   function searchItem(sText)
   {
      var aWords = sText.split(" ");
      var eaFound = new ank.utils.ExtendedArray();
      var i = 0;
      while(i < this._aItems.length)
      {
         if(this.hasWords(this._aItems[i].name,aWords))
         {
            eaFound.push(new dofus.datacenter.Item(0,Number(this._aItems[i].id)));
         }
         i = i + 1;
      }
      eaFound.sortOn(["_itemLevel","_itemName"],Array.NUMERIC | Array.CASEINSENSITIVE);
      this._lstItems.dataProvider = eaFound;
      this._lblSearchCount.text = eaFound.length != 0 ? eaFound.length + " " + ank.utils.PatternDecoder.combine(this.api.lang.getText("OBJECTS"),"m",eaFound.length < 2) : this.api.lang.getText("NO_BIGSTORE_SEARCH_RESULT");
      this._btnView.enabled = false;
   }
   function hasWords(sName, aWords)
   {
      var i = 0;
      while(i < aWords.length)
      {
         if(sName.indexOf(aWords[i]) == -1)
         {
            return false;
         }
         i = i + 1;
      }
      return true;
   }
   function itemdblClick(oEvent)
   {
      this.click({target:this._btnView});
   }
   function click(oEvent)
   {
      var _loc3_;
      switch(oEvent.target._name)
      {
         case "_btnClose":
         case "_btnClose2":
            this.callClose();
            break;
         case "_btnView":
            _loc3_ = this._lstItems.selectedItem;
            if(_loc3_ == undefined)
            {
               return undefined;
            }
            this.api.network.Exchange.bigStoreSearch(_loc3_.type,_loc3_.unicID);
            this.api.network.Exchange.getItemMiddlePriceInBigStore(_loc3_.unicID);
         default:
            return;
      }
   }
   function change(oEvent)
   {
      var _loc3_ = dofus.utils.TextSearch.normalize(this._tiSearch.text);
      if(_loc3_.split(" ").join("").length >= MIN_CHARACTERS)
      {
         this.searchItem(_loc3_);
      }
      else
      {
         this._lstItems.dataProvider = new ank.utils.ExtendedArray();
         if(this._lblSearchCount.text != undefined)
         {
            this._lblSearchCount.text = "";
         }
      }
      this._oParent.defaultSearch = this._tiSearch.text;
   }
   function itemSelected(oEvent)
   {
      this._btnView.enabled = true;
   }
}
