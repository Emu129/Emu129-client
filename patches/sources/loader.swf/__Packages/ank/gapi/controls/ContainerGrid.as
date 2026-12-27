class ank.gapi.controls.ContainerGrid extends ank.gapi.core.UIBasicComponent
{
   var __height;
   var __width;
   var _eaDataProvider;
   var _mcMask;
   var _mcScrollContent;
   var _nSelectedIndex;
   var _sbVertical;
   var _target;
   var addToQueue;
   var attachMovie;
   var createEmptyMovieClip;
   var dispatchEvent;
   static var CLASS_NAME = "ContainerGrid";
   var _bMultipleSelection = false;
   // Objets choisis en plus avec Ctrl, comme dans Dofus Retro (EMU129-142)
   var _aSelectedItems;
   var _nVisibleRowCount = 3;
   var _nVisibleColumnCount = 3;
   var _nRowCount = 1;
   var _bInvalidateLayout = false;
   var _bScrollBar = true;
   var _bSelectable = true;
   var _nScrollPosition = 0;
   var _nStyleMargin = 0;
   function ContainerGrid()
   {
      super();
   }
   function set selectable(bSelectable)
   {
      this._bSelectable = bSelectable;
   }
   function get selectable()
   {
      return this._bSelectable;
   }
   function set visibleRowCount(nVisibleRowCount)
   {
      this._nVisibleRowCount = nVisibleRowCount;
   }
   function get visibleRowCount()
   {
      return this._nVisibleRowCount;
   }
   function set visibleColumnCount(nVisibleColumnCount)
   {
      this._nVisibleColumnCount = nVisibleColumnCount;
   }
   function get visibleColumnCount()
   {
      return this._nVisibleColumnCount;
   }
   function set dataProvider(eaDataProvider)
   {
      this._eaDataProvider = eaDataProvider;
      this._eaDataProvider.addEventListener("modelChanged",this);
      this.modelChanged();
      var _loc3_ = this.getMaxRow();
      if(this._nScrollPosition > _loc3_)
      {
         this.setVPosition(_loc3_);
      }
   }
   function get dataProvider()
   {
      return this._eaDataProvider;
   }
   function set selectedIndex(nSelectedIndex)
   {
      this.setSelectedItem(nSelectedIndex);
   }
   function get selectedIndex()
   {
      return this._nSelectedIndex;
   }
   function get selectedItem()
   {
      return this._mcScrollContent["c" + this._nSelectedIndex];
   }
   function set scrollBar(bScrollBar)
   {
      this._bScrollBar = bScrollBar;
   }
   function get scrollBar()
   {
      return this._bScrollBar;
   }
   function set multipleSelection(bMultipleSelection)
   {
      this._bMultipleSelection = bMultipleSelection;
      this._aSelectedItems = [];
   }
   function get multipleSelection()
   {
      return this._bMultipleSelection;
   }
   function isAddingToSelection()
   {
      return this._bMultipleSelection && Key.isDown(ank.gapi.controls.List.MULTIPLE_SELECTION_KEY);
   }
   function getSelectionRank(oItem)
   {
      var i = 0;
      while(i < this._aSelectedItems.length)
      {
         if(this._aSelectedItems[i] == oItem)
         {
            return i;
         }
         i = i + 1;
      }
      return -1;
   }
   // bKeepSelected : un objet déjà choisi le reste (survol)
   function addToSelection(mcContainer, bKeepSelected)
   {
      var oItem = mcContainer.contentData;
      if(oItem == undefined)
      {
         return undefined;
      }
      var nRank = this.getSelectionRank(oItem);
      if(nRank == -1)
      {
         this._aSelectedItems.push(oItem);
         mcContainer.selected = true;
         return undefined;
      }
      if(!bKeepSelected)
      {
         this._aSelectedItems.splice(nRank,1);
         mcContainer.selected = false;
      }
   }
   // Objets choisis ; celui du double clic en fait toujours partie
   function getSelectedItems(oClicked)
   {
      var aItems = this._aSelectedItems.concat();
      if(oClicked != undefined && this.getSelectionRank(oClicked) == -1)
      {
         aItems.push(oClicked);
      }
      return aItems;
   }
   function setVPosition(nPosition)
   {
      var _loc3_ = this.getMaxRow();
      if(nPosition > _loc3_)
      {
         nPosition = _loc3_;
      }
      if(nPosition < 0)
      {
         nPosition = 0;
      }
      var _loc4_;
      if(this._nScrollPosition != nPosition)
      {
         this._nScrollPosition = nPosition;
         this.setScrollBarProperties();
         _loc4_ = this.__height / this._nVisibleRowCount;
         this.layoutContent();
         this.dispatchEvent({type:"scroll"});
      }
   }
   function getContainer(nIndex)
   {
      return ank.gapi.controls.Container(this._mcScrollContent["c" + nIndex]);
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.createEmptyMovieClip("_mcScrollContent",10);
      this.createEmptyMovieClip("_mcMask",20);
      this.drawRoundRect(this._mcMask,0,0,1,1,0,0);
      this._mcScrollContent.setMask(this._mcMask);
      if(this._bScrollBar)
      {
         this.attachMovie("ScrollBar","_sbVertical",30);
         this._sbVertical.addEventListener("scroll",this);
      }
      ank.utils.MouseEvents.addListener(this);
   }
   function size()
   {
      super.size();
      this.arrange();
   }
   function arrange()
   {
      if(this._bScrollBar)
      {
         this._sbVertical.setSize(this.__height);
         this._sbVertical.move(this.__width - this._sbVertical.width,0);
      }
      this._mcMask._width = this.__width - (!this._bScrollBar ? 0 : this._sbVertical.width);
      this._mcMask._height = this.__height;
      this.setScrollBarProperties();
      this._bInvalidateLayout = this._bInitialized;
      this.layoutContent();
   }
   function layoutContent()
   {
      var _loc2_ = (this.__width - (!this._bScrollBar ? 0 : this._sbVertical.width)) / this._nVisibleColumnCount;
      var _loc3_ = this.__height / this._nVisibleRowCount;
      var _loc4_ = 0;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      if(!this._bInvalidateLayout)
      {
         _loc5_ = 0;
         while(_loc5_ < this._nVisibleRowCount)
         {
            _loc6_ = 0;
            while(_loc6_ < this._nVisibleColumnCount)
            {
               _loc7_ = this._mcScrollContent["c" + _loc4_];
               if(_loc7_ == undefined)
               {
                  _loc7_ = ank.gapi.controls.Container(this._mcScrollContent.attachMovie("Container","c" + _loc4_,_loc4_,{margin:this._nStyleMargin}));
                  _loc7_.addEventListener("drag",this);
                  _loc7_.addEventListener("drop",this);
                  _loc7_.addEventListener("over",this);
                  _loc7_.addEventListener("out",this);
                  _loc7_.addEventListener("click",this);
                  _loc7_.addEventListener("dblClick",this);
               }
               _loc7_._x = _loc2_ * _loc6_;
               _loc7_._y = _loc3_ * _loc5_;
               _loc7_.setSize(_loc2_,_loc3_);
               _loc4_ = _loc4_ + 1;
               _loc6_ = _loc6_ + 1;
            }
            _loc5_ = _loc5_ + 1;
         }
      }
      var _loc8_ = 0;
      _loc4_ = this._nScrollPosition * this._nVisibleColumnCount;
      var _loc9_ = 0;
      var _loc10_;
      var _loc11_;
      while(_loc9_ < this._nVisibleRowCount)
      {
         _loc10_ = 0;
         while(_loc10_ < this._nVisibleColumnCount)
         {
            _loc11_ = this._mcScrollContent["c" + _loc8_];
            _loc11_.showLabel = this._eaDataProvider[_loc4_].label != undefined && this._eaDataProvider[_loc4_].label > 0;
            _loc11_.contentData = this._eaDataProvider[_loc4_];
            _loc11_.id = _loc4_;
            if(!this._bMultipleSelection ? _loc4_ == this._nSelectedIndex : this.getSelectionRank(_loc11_.contentData) != -1)
            {
               _loc11_.selected = true;
            }
            else
            {
               _loc11_.selected = false;
            }
            _loc11_.enabled = this._bEnabled;
            _loc4_ = _loc4_ + 1;
            _loc8_ = _loc8_ + 1;
            _loc10_ = _loc10_ + 1;
         }
         _loc9_ = _loc9_ + 1;
      }
      if(this._bInvalidateLayout)
      {
      }
      this._bInvalidateLayout = false;
   }
   function draw()
   {
      this._bInvalidateLayout = !this._bInitialized;
      this.layoutContent();
      var _loc2_ = this.getStyle();
      var _loc3_ = _loc2_.containerbackground;
      var _loc4_ = _loc2_.containerborder;
      var _loc5_ = _loc2_.containerhighlight;
      this._nStyleMargin = _loc2_.containermargin;
      var _loc6_;
      for(var k in this._mcScrollContent)
      {
         _loc6_ = this._mcScrollContent[k];
         _loc6_.backgroundRenderer = _loc3_;
         _loc6_.borderRenderer = _loc4_;
         _loc6_.highlightRenderer = _loc5_;
         _loc6_.margin = this._nStyleMargin;
         _loc6_.styleName = _loc2_.containerstyle;
      }
      if(this._bScrollBar)
      {
         this._sbVertical.styleName = _loc2_.scrollbarstyle;
      }
   }
   function setEnabled()
   {
      for(var k in this._mcScrollContent)
      {
         this._mcScrollContent[k].enabled = this._bEnabled;
      }
      this.addToQueue({object:this,method:function()
      {
         this._sbVertical.enabled = this._bEnabled;
      }});
   }
   function getMaxRow()
   {
      return Math.ceil(this._eaDataProvider.length / this._nVisibleColumnCount) - this._nVisibleRowCount;
   }
   function setScrollBarProperties()
   {
      var _loc2_ = this._nRowCount - this._nVisibleRowCount;
      var _loc3_ = this._nVisibleRowCount * (_loc2_ / this._nRowCount);
      this._sbVertical.setScrollProperties(_loc3_,0,_loc2_);
      this._sbVertical.scrollPosition = this._nScrollPosition;
   }
   function getItemById(nIndex)
   {
      var _loc3_ = 0;
      var _loc4_ = 0;
      var _loc5_ = 0;
      var _loc6_;
      var _loc7_;
      while(_loc5_ < this._nVisibleRowCount)
      {
         _loc6_ = 0;
         while(_loc6_ < this._nVisibleColumnCount)
         {
            _loc7_ = this._mcScrollContent["c" + _loc3_];
            if(nIndex == _loc7_.id)
            {
               return _loc7_;
            }
            _loc3_ = _loc3_ + 1;
            _loc6_ = _loc6_ + 1;
         }
         _loc5_ = _loc5_ + 1;
      }
   }
   function setSelectedItem(nIndex)
   {
      var _loc3_ = 0;
      var _loc4_ = 0;
      var _loc5_ = 0;
      var _loc6_;
      var _loc7_;
      while(_loc5_ < this._nVisibleRowCount)
      {
         _loc6_ = 0;
         while(_loc6_ < this._nVisibleColumnCount)
         {
            _loc7_ = this._mcScrollContent["c" + _loc3_];
            if(nIndex == _loc7_.id)
            {
               nIndex = _loc3_;
               _loc4_ = _loc7_.id;
            }
            _loc3_ = _loc3_ + 1;
            _loc6_ = _loc6_ + 1;
         }
         _loc5_ = _loc5_ + 1;
      }
      var _loc8_;
      var _loc9_;
      if(this._nSelectedIndex != _loc4_)
      {
         _loc8_ = this.getItemById(this._nSelectedIndex);
         _loc9_ = this._mcScrollContent["c" + nIndex];
         if(_loc9_.contentData == undefined)
         {
            return undefined;
         }
         _loc8_.selected = false;
         _loc9_.selected = true;
         this._nSelectedIndex = _loc4_;
      }
   }
   function modelChanged(oEvent)
   {
      this._aSelectedItems = [];
      this._nRowCount = Math.ceil(this._eaDataProvider.length / this._nVisibleColumnCount);
      this._bInvalidateLayout = true;
      this.layoutContent();
      this.draw();
      this.setScrollBarProperties();
   }
   function scroll(oEvent)
   {
      this.setVPosition(oEvent.target.scrollPosition);
   }
   function drag(oEvent)
   {
      this.dispatchEvent({type:"dragItem",target:oEvent.target});
   }
   function drop(oEvent)
   {
      this.dispatchEvent({type:"dropItem",target:oEvent.target});
   }
   function over(oEvent)
   {
      if(this.isAddingToSelection() && Key.isDown(Key.SHIFT))
      {
         this.addToSelection(oEvent.target,true);
      }
      this.dispatchEvent({type:"overItem",target:oEvent.target});
   }
   function out(oEvent)
   {
      this.dispatchEvent({type:"outItem",target:oEvent.target});
   }
   function click(oEvent)
   {
      if(this.isAddingToSelection())
      {
         this.addToSelection(oEvent.target,false);
      }
      else if(this._bSelectable)
      {
         this.setSelectedItem(oEvent.target.id);
         if(this._bMultipleSelection)
         {
            this._aSelectedItems = oEvent.target.contentData != undefined ? [oEvent.target.contentData] : [];
            this.layoutContent();
         }
      }
      this.dispatchEvent({type:"selectItem",target:oEvent.target,owner:this});
   }
   function dblClick(oEvent)
   {
      var aTargets = !this.isAddingToSelection() ? [oEvent.target.contentData] : this.getSelectedItems(oEvent.target.contentData);
      this.dispatchEvent({type:"dblClickItem",target:oEvent.target,owner:this,targets:aTargets});
   }
   function onMouseWheel(nDelta, mc)
   {
      if(String(mc._target).indexOf(this._target) != -1)
      {
         this._sbVertical.scrollPosition -= nDelta <= 0 ? -1 : 1;
      }
   }
}
