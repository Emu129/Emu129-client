class ank.gapi.controls.List extends ank.gapi.core.UIBasicComponent
{
   var __height;
   var __width;
   var _eaDataProvider;
   var _mcContent;
   var _mcMask;
   var _nMaskWidth;
   var _nSelectedIndex;
   var _sbVertical;
   var _target;
   var attachMovie;
   var createEmptyMovieClip;
   var dispatchEvent;
   static var CLASS_NAME = "List";
   // Touche qui ajoute une ligne à la sélection ; avec Majuscule, les lignes survolées s'ajoutent (Retro, EMU129-142)
   static var MULTIPLE_SELECTION_KEY = Key.CONTROL;
   var _aRows = new Array();
   var _nRowHeight = 20;
   var _bInvalidateLayout = true;
   var _bInvalidateScrollBar = true;
   var _nScrollPosition = 0;
   var _sCellRenderer = "DefaultCellRenderer";
   var _bMultipleSelection = false;
   var _bAutoScroll = false;
   var _bDblClickEnabled = false;
   function List()
   {
      super();
   }
   function set multipleSelection(bMultipleSelection)
   {
      this._bMultipleSelection = bMultipleSelection;
   }
   function get multipleSelection()
   {
      return this._bMultipleSelection;
   }
   function set rowHeight(nRowHeight)
   {
      if(nRowHeight == 0)
      {
         return;
      }
      this._nRowHeight = nRowHeight;
   }
   function get rowHeight()
   {
      return this._nRowHeight;
   }
   function set cellRenderer(sCellRenderer)
   {
      if(sCellRenderer != undefined)
      {
         this._sCellRenderer = sCellRenderer;
      }
   }
   function get cellRenderer()
   {
      return this._sCellRenderer;
   }
   function set dataProvider(ea)
   {
      delete this._nSelectedIndex;
      this._eaDataProvider = ea;
      this._eaDataProvider.addEventListener("modelChanged",this);
      var _loc3_ = Math.ceil(this.__height / this._nRowHeight);
      if(ea.length <= _loc3_)
      {
         this.setVPosition(0);
      }
      this.modelChanged();
   }
   function get dataProvider()
   {
      return this._eaDataProvider;
   }
   function set selectedIndex(nIndex)
   {
      var _loc3_ = this._mcContent["row" + (nIndex - this._nScrollPosition)];
      this._nSelectedIndex = nIndex;
      this.layoutSelection(nIndex,_loc3_);
   }
   function get selectedIndex()
   {
      return this._nSelectedIndex;
   }
   function get selectedItem()
   {
      return this._eaDataProvider[this._nSelectedIndex];
   }
   function set autoScroll(bAutoScroll)
   {
      this._bAutoScroll = bAutoScroll;
   }
   function get autoScroll()
   {
      return this._bAutoScroll;
   }
   function set dblClickEnabled(bDblClickEnabled)
   {
      this._bDblClickEnabled = bDblClickEnabled;
   }
   function get dblClickEnabled()
   {
      return this._bDblClickEnabled;
   }
   function addItem(oItem)
   {
      this._aRows.push({item:oItem,selected:false});
      this.setScrollBarProperties(true);
      this.layoutContent();
   }
   function addItemAt(oItem, nIndex)
   {
      this._aRows.splice(nIndex,0,{item:oItem,selected:false});
      this.setScrollBarProperties(true);
      this.layoutContent();
   }
   function removeItemAt(oItem, nIndex)
   {
      this._aRows.splice(nIndex,1);
      this.setScrollBarProperties(true);
      this.layoutContent();
   }
   function removeAll()
   {
      this._aRows = new Array();
      this.setScrollBarProperties(true);
      this.layoutContent();
   }
   function setVPosition(nPosition, bForced)
   {
      var _loc4_ = this._eaDataProvider.length - Math.floor(this.__height / this._nRowHeight);
      if(nPosition > _loc4_)
      {
         nPosition = _loc4_;
      }
      if(nPosition < 0)
      {
         nPosition = 0;
      }
      if(this._nScrollPosition != nPosition || bForced)
      {
         this._nScrollPosition = nPosition;
         this.setScrollBarProperties(bForced == true);
         this.layoutContent();
      }
   }
   function sortOn(sPropName, nOption)
   {
      // Deux lignes à égalité gardent leur ordre, comme dans Dofus Retro (EMU129-150)
      var nLength = this._eaDataProvider.length;
      if(nLength == 0 || typeof this._eaDataProvider[0] != "object")
      {
         this._eaDataProvider.sortOn(sPropName,nOption);
         this.modelChanged();
         return undefined;
      }
      var aNames = !(sPropName instanceof Array) ? [sPropName] : sPropName.concat();
      var aOptions = [];
      var i = 0;
      while(i < aNames.length)
      {
         aOptions.push(!(nOption instanceof Array) ? (nOption != undefined ? Number(nOption) : 0) : nOption[i]);
         i++;
      }
      i = 0;
      while(i < nLength)
      {
         this._eaDataProvider[i].__sortIndex = i;
         i++;
      }
      aNames.push("__sortIndex");
      aOptions.push(Array.NUMERIC);
      this._eaDataProvider.sortOn(aNames,aOptions);
      i = 0;
      while(i < nLength)
      {
         delete this._eaDataProvider[i].__sortIndex;
         i++;
      }
      this.modelChanged();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.attachMovie("ScrollBar","_sbVertical",10,{styleName:this.styleName});
      this._sbVertical.addEventListener("scroll",this);
      this.createEmptyMovieClip("_mcContent",20);
      this.createEmptyMovieClip("_mcMask",30);
      this.drawRoundRect(this._mcMask,0,0,100,100,0,16711680);
      this._mcContent.setMask(this._mcMask);
      ank.utils.MouseEvents.addListener(this);
   }
   function size()
   {
      super.size();
      this._bInvalidateScrollBar = true;
      this.arrange();
      if(this.initialized)
      {
         this.setVPosition(this._nScrollPosition,true);
      }
   }
   function draw()
   {
      if(this.styleName == "none")
      {
         return undefined;
      }
      var _loc2_ = this.getStyle();
      for(var k in this._mcContent)
      {
         this._mcContent[k].styleName = this.styleName;
      }
      this._sbVertical.styleName = _loc2_.scrollbarstyle;
   }
   function arrange()
   {
      if(this._bInvalidateScrollBar)
      {
         this.setScrollBarProperties(false);
      }
      if(this._sbVertical._visible)
      {
         this._sbVertical.setSize(this.__height);
         this._sbVertical._x = this.__width - this._sbVertical.width;
         this._sbVertical._y = 0;
      }
      this._nMaskWidth = !this._sbVertical._visible ? this.__width : this.__width - this._sbVertical.width;
      this._mcMask._width = this._nMaskWidth;
      this._mcMask._height = this.__height;
      this._bInvalidateLayout = true;
      this.layoutContent();
   }
   function layoutContent()
   {
      var _loc2_ = Math.ceil(this.__height / this._nRowHeight);
      var _loc3_ = 0;
      var _loc4_;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      var _loc9_;
      while(_loc3_ < _loc2_)
      {
         _loc4_ = this._mcContent["row" + _loc3_];
         if(_loc4_ == undefined)
         {
            _loc4_ = ank.gapi.controls.list.SelectableRow(this._mcContent.attachMovie("SelectableRow","row" + _loc3_,_loc3_,{_x:0,_y:_loc3_ * this._nRowHeight,index:_loc3_,styleName:this.styleName,enabled:this._bEnabled,gapi:this.gapi}));
            _loc4_.setCellRenderer(this._sCellRenderer);
            _loc4_.addEventListener("itemSelected",this);
            _loc4_.addEventListener("itemdblClick",this);
            _loc4_.addEventListener("itemRollOver",this);
            _loc4_.addEventListener("itemRollOut",this);
            _loc4_.addEventListener("itemDrag",this);
            _loc4_.addEventListener("itemDrop",this);
         }
         _loc5_ = _loc3_ + this._nScrollPosition;
         if(this._bInvalidateLayout)
         {
            _loc4_.setSize(this._nMaskWidth,this._nRowHeight);
         }
         _loc6_ = this._aRows[_loc5_];
         _loc7_ = _loc6_.item;
         _loc8_ = typeof _loc7_ != "string" ? _loc7_.label : _loc7_;
         _loc9_ = !((_loc6_.selected || _loc5_ == this._nSelectedIndex) && _loc7_ != undefined) ? "normal" : "selected";
         _loc4_.setValue(_loc8_,_loc7_,_loc9_);
         _loc4_.itemIndex = _loc5_;
         _loc3_ = _loc3_ + 1;
      }
      this._bInvalidateLayout = false;
   }
   function addScrollBar(bArrange)
   {
      if(!this._sbVertical._visible)
      {
         this._sbVertical._visible = true;
         if(bArrange)
         {
            this.arrange();
         }
      }
   }
   function removeScrollBar(bArrange)
   {
      if(this._sbVertical._visible)
      {
         this._sbVertical._visible = false;
         if(bArrange)
         {
            this.arrange();
         }
      }
   }
   function setScrollBarProperties(bArrange)
   {
      this._bInvalidateScrollBar = false;
      var _loc3_ = Math.floor(this.__height / this._nRowHeight);
      var _loc4_ = this._aRows.length - _loc3_;
      var _loc5_ = _loc3_ * (_loc4_ / this._aRows.length);
      if(_loc3_ >= this._aRows.length || this._aRows.length == 0)
      {
         this.removeScrollBar(bArrange);
      }
      else
      {
         this.addScrollBar(bArrange);
         this._sbVertical.setScrollProperties(_loc5_,0,_loc4_);
         this._sbVertical.scrollPosition = this._nScrollPosition;
      }
   }
   function getSelectedItems()
   {
      var aItems = [];
      var i = 0;
      while(i < this._aRows.length)
      {
         if(this._aRows[i].selected)
         {
            aItems.push(this._aRows[i].item);
         }
         i = i + 1;
      }
      return aItems;
   }
   function unselectAll()
   {
      var i = 0;
      while(i < this._aRows.length)
      {
         if(this._aRows[i].selected)
         {
            this._aRows[i].selected = false;
            this._mcContent["row" + (i - this._nScrollPosition)].setState("normal");
         }
         i = i + 1;
      }
   }
   // bKeepSelected : une ligne déjà choisie le reste (survol)
   function layoutSelection(nIndex, srRow, bKeepSelected)
   {
      if(nIndex == undefined)
      {
         nIndex = this._nSelectedIndex;
      }
      var bAdding = this._bMultipleSelection && Key.isDown(MULTIPLE_SELECTION_KEY);
      if(!bAdding)
      {
         this.unselectAll();
      }
      var oRow = this._aRows[nIndex];
      if(oRow == undefined)
      {
         return undefined;
      }
      if(oRow.selected && bAdding && !bKeepSelected)
      {
         oRow.selected = false;
         srRow.setState("normal");
         return undefined;
      }
      oRow.selected = true;
      srRow.setState("selected");
   }
   function modelChanged()
   {
      this.selectedIndex = -1;
      this._aRows = new Array();
      var _loc2_ = this._eaDataProvider.length;
      var _loc3_ = 0;
      while(_loc3_ < _loc2_)
      {
         this._aRows[_loc3_] = {item:this._eaDataProvider[_loc3_],selected:false};
         _loc3_ = _loc3_ + 1;
      }
      if(this._bAutoScroll)
      {
         this.setVPosition(_loc2_,true);
      }
      else
      {
         this.setScrollBarProperties(true);
         this.layoutContent();
      }
   }
   function scroll(oEvent)
   {
      this.setVPosition(oEvent.target.scrollPosition);
   }
   function itemSelected(oEvent)
   {
      var _loc3_ = oEvent.target.itemIndex;
      var _loc4_ = oEvent.target;
      this._nSelectedIndex = _loc3_;
      this.layoutSelection(_loc3_,_loc4_);
      this.dispatchEvent({type:"itemSelected",row:oEvent.target,targets:this.getSelectedItems()});
   }
   function itemdblClick(oEvent)
   {
      var _loc3_ = oEvent.target.itemIndex;
      var _loc4_ = oEvent.target;
      this._nSelectedIndex = _loc3_;
      this.layoutSelection(_loc3_,_loc4_);
      this.dispatchEvent({type:"itemdblClick",row:oEvent.target,targets:this.getSelectedItems()});
   }
   function itemRollOver(oEvent)
   {
      if(this._bMultipleSelection && Key.isDown(MULTIPLE_SELECTION_KEY) && Key.isDown(Key.SHIFT))
      {
         this.layoutSelection(oEvent.target.itemIndex,oEvent.target,true);
      }
      this.dispatchEvent({type:"itemRollOver",row:oEvent.target,targets:this.getSelectedItems()});
   }
   function itemRollOut(oEvent)
   {
      this.dispatchEvent({type:"itemRollOut",row:oEvent.target,targets:this.getSelectedItems()});
   }
   function itemDrag(oEvent)
   {
      this.dispatchEvent({type:"itemDrag",row:oEvent.target});
   }
   function itemDrop(oEvent)
   {
      this.dispatchEvent({type:"itemDrop",row:oEvent.target});
   }
   function isMouseOver()
   {
      return this._visible && this._xmouse >= 0 && this._xmouse < this.__width && this._ymouse >= 0 && this._ymouse < this.__height;
   }
   function onMouseWheel(nDelta, mc)
   {
      // Ruffle ne dit pas toujours quel clip est sous la souris
      if(mc == undefined ? this.isMouseOver() : String(mc._target).indexOf(this._target) != -1)
      {
         this.setVPosition(this._nScrollPosition - nDelta);
      }
   }
}
