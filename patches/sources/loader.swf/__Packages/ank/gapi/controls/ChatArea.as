class ank.gapi.controls.ChatArea extends ank.gapi.core.UIBasicComponent
{
   var __height;
   var __width;
   var _parent;
   var _sText;
   var _sbVertical;
   var _tText;
   var _target;
   var _tfFormatter;
   var addToQueue;
   var attachMovie;
   var createTextField;
   var dispatchEvent;
   static var CLASS_NAME = "ChatArea";
   static var STOP_SCROLL_LENGTH = 6;
   var _bSelectable = false;
   var _bWordWrap = true;
   var _sScrollBarSide = "right";
   var _nScrollBarMargin = 0;
   var _bHideScrollBar = false;
   var _bUseMouseWheel = true;
   var _bInvalidateMaxScrollStop = false;
   var _nPreviousMaxscroll = 1;
   // Place dans le texte, rendue après chaque message quand le joueur est remonté lire (Dofus Retro)
   var _nScrollPosition = 1;
   var _bAutoScrolling = true;
   function ChatArea()
   {
      super();
   }
   function set selectable(bSelectable)
   {
      this._bSelectable = bSelectable;
      if(this._bInitialized)
      {
         this.addToQueue({object:this,method:this.setTextFieldProperties});
      }
   }
   function get selectable()
   {
      return this._bSelectable;
   }
   function set wordWrap(bWordWrap)
   {
      this._bWordWrap = bWordWrap;
      if(this._bInitialized)
      {
         this.addToQueue({object:this,method:this.setTextFieldProperties});
      }
   }
   function get wordWrap()
   {
      return this._bWordWrap;
   }
   function set text(sText)
   {
      this._sText = sText;
      if(this.initialized)
      {
         this.setTextFieldProperties();
      }
   }
   function get text()
   {
      return this._tText.text;
   }
   function get isAutoScrollingEnabled()
   {
      return this._bAutoScrolling;
   }
   function set isAutoScrollingEnabled(bAutoScrolling)
   {
      this._bAutoScrolling = bAutoScrolling;
   }
   function get htmlText()
   {
      return this._tText.htmlText;
   }
   function set scrollBarSide(sScrollBarSide)
   {
      this._sScrollBarSide = sScrollBarSide;
   }
   function get scrollBarSide()
   {
      return this._sScrollBarSide;
   }
   function set scrollBarMargin(nScrollBarMargin)
   {
      this._nScrollBarMargin = nScrollBarMargin;
   }
   function get scrollBarMargin()
   {
      return this._nScrollBarMargin;
   }
   function set hideScrollBar(bHideScrollBar)
   {
      this._bHideScrollBar = bHideScrollBar;
   }
   function get hideScrollBar()
   {
      return this._bHideScrollBar;
   }
   function set useMouseWheel(bUseMouseWheel)
   {
      this._bUseMouseWheel = bUseMouseWheel;
   }
   function get useMouseWheel()
   {
      return this._bUseMouseWheel;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
      this._tfFormatter = new TextFormat();
   }
   function createChildren()
   {
      this.createTextField("_tText",10,0,0,this.__width - 2,this.__height - 2);
      this._tText._x = 1;
      this._tText._y = 1;
      this._tText.addListener(this);
      this._tText.onSetFocus = function()
      {
         this._parent.onSetFocus();
      };
      this._tText.onKillFocus = function()
      {
         this._parent.onKillFocus();
      };
      this._tText.mouseWheelEnabled = true;
      this.addToQueue({object:this,method:this.setTextFieldProperties});
      ank.utils.MouseEvents.addListener(this);
   }
   function size()
   {
      super.size();
      this.arrange();
   }
   function arrange()
   {
      this._tText._height = this.__height;
      this._tText._width = this.__width;
      this._bInvalidateMaxScrollStop = true;
      this.setTextFieldProperties();
   }
   function draw()
   {
      var _loc2_ = this.getStyle();
      this._tfFormatter = new TextFormat();
      this._tfFormatter.font = _loc2_.font;
      this._tfFormatter.align = _loc2_.align;
      this._tfFormatter.size = _loc2_.size;
      this._tfFormatter.color = _loc2_.color;
      this._tfFormatter.bold = _loc2_.bold;
      this._tfFormatter.italic = _loc2_.italic;
      this._tText.embedFonts = _loc2_.embedfonts;
      this._tText.antiAliasType = _loc2_.antialiastype;
      this._sbVertical.styleName = _loc2_.scrollbarstyle;
      if(_loc2_.filters != undefined)
      {
         this._tText.filters = _loc2_.filters;
      }
   }
   function setTextFieldProperties()
   {
      if(this._tText != undefined)
      {
         this.setTextFieldProperty("wordWrap",this._bWordWrap == true);
         this.setTextFieldProperty("multiline",true);
         this.setTextFieldProperty("selectable",this._bSelectable == true);
         this.setTextFieldProperty("embedFonts",this.getStyle().embedfonts == true);
         this.setTextFieldProperty("type","dynamic");
         this.setTextFieldProperty("html",true);
         if(this._tfFormatter.font != undefined)
         {
            this._tText.setNewTextFormat(this._tfFormatter);
            if(this._sText != undefined)
            {
               this._nPreviousMaxscroll = this._tText.maxscroll;
               this.setTextWithBottomStart();
            }
            if(!this.isFormatted())
            {
               this._tText.setTextFormat(this._tfFormatter);
            }
         }
         this.onChanged();
      }
   }
   // Ruffle remet tout le texte en page à chaque propriété donnée au champ, même à la valeur qu'elle a déjà : six fois par
   // message, ce qui figeait le jeu (EMU129-319)
   function setTextFieldProperty(sName, oValue)
   {
      if(this._tText[sName] != oValue)
      {
         this._tText[sName] = oValue;
      }
   }
   function setTextWidth(nWidth)
   {
      // Une largeur est arrondie au vingtième de pixel
      if(Math.abs(this._tText._width - nWidth) > 0.1)
      {
         this._tText._width = nWidth;
      }
   }
   // Le texte a déjà le format du style : le plus souvent, il l'a pris de setNewTextFormat
   function isFormatted()
   {
      var oFormat = this._tText.getTextFormat();
      var aNames = ["font","align","size","color","bold","italic"];
      var i = 0;
      while(i < aNames.length)
      {
         var oWanted = this._tfFormatter[aNames[i]];
         if(oWanted != undefined && oFormat[aNames[i]] != oWanted)
         {
            return false;
         }
         i = i + 1;
      }
      return true;
   }
   function addScrollBar()
   {
      if(this._sbVertical == undefined)
      {
         this.attachMovie("ScrollBar","_sbVertical",20,{styleName:this.getStyle().scrollbarstyle,_visible:!this._bHideScrollBar});
         this._sbVertical.addEventListener("scroll",this);
      }
      this._sbVertical.setSize(this.__height - 2);
      this._sbVertical._y = 1;
      this._sbVertical._x = this._sScrollBarSide != "right" ? 0 : this.__width - this._sbVertical._width - 3;
      if(this._bHideScrollBar)
      {
         this.setTextWidth(this.__width);
         this._tText._x = 0;
      }
      else
      {
         this.setTextWidth(this.__width - this._sbVertical._width - 3 - this._nScrollBarMargin);
         this._tText._x = this._sScrollBarSide != "right" ? this._sbVertical._width + this._nScrollBarMargin : 0;
      }
      // La place est lue avant de régler la barre, qui l'envoie à son tour
      var _loc2_ = this._nScrollPosition;
      this.setScrollBarPosition();
      if(this._bAutoScrolling && Math.abs(this._nPreviousMaxscroll - _loc2_) < STOP_SCROLL_LENGTH || this._bInvalidateMaxScrollStop)
      {
         _loc2_ = this._tText.maxscroll;
      }
      this._bInvalidateMaxScrollStop = false;
      this._tText.scroll = _loc2_;
      this._nScrollPosition = _loc2_;
      this._sbVertical.scrollPosition = _loc2_;
   }
   function setScrollBarPosition()
   {
      var _loc2_ = this._tText.textHeight;
      var _loc3_ = 0.9 * this._tText._height / _loc2_ * this._tText.maxscroll;
      this._sbVertical.setScrollProperties(_loc3_,0,this._tText.maxscroll);
      this._sbVertical.scrollPosition = this._tText.scroll;
   }
   function setTextWithBottomStart()
   {
      this._tText.text = "";
      var _loc2_ = 0;
      while(this._tText.maxscroll == 1 && _loc2_ < 50)
      {
         this._tText.text += "\n";
         _loc2_ = _loc2_ + 1;
      }
      this._tText.htmlText += this._sText;
   }
   function onMouseWheel(nDelta, mc)
   {
      if(!this._bUseMouseWheel)
      {
         return undefined;
      }
      if(String(mc._target).indexOf(this._target) != -1)
      {
         this._sbVertical.scrollPosition -= nDelta;
      }
   }
   function onChanged()
   {
      this.addScrollBar();
   }
   function onScroller()
   {
      this.setScrollBarPosition();
   }
   function scroll(oEvent)
   {
      if(oEvent.target == this._sbVertical)
      {
         this._tText.scroll = oEvent.target.scrollPosition;
         this._nScrollPosition = this._tText.scroll;
      }
   }
   function onHref(sParams)
   {
      this.dispatchEvent({type:"href",params:sParams});
   }
   function onSetFocus()
   {
      fscommand("trapallkeys","false");
   }
   function onKillFocus()
   {
      fscommand("trapallkeys","true");
   }
}
