class dofus.graphics.gapi.controls.Chat extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _bSmileysOpened;
   var _btnFilter0;
   var _btnFilter1;
   var _btnFilter2;
   var _btnFilter3;
   var _btnFilter4;
   var _btnFilter5;
   var _btnFilter6;
   var _btnFilter7;
   var _btnFilter8;
   var _btnFilter9;
   var _btnFilter10;
   var _btnFilter11;
   var _btnOpenClose;
   var _btnSitDown;
   var _btnSmileys;
   var _sSmileys;
   var _txtChat;
   var _y;
   var addToQueue;
   var api;
   var dispatchEvent;
   var gapi;
   static var CLASS_NAME = "Chat";
   static var OPEN_OFFSET = 350;
   var _bOpened = false;
   // Dans l'affichage 16/9, le texte est dans un panneau à côté du jeu : il n'y a plus rien à agrandir
   var _bDetached = false;
   function Chat()
   {
      super();
   }
   function get filters()
   {
      return new Array(this._btnFilter0.selected,this._btnFilter1.selected,this._btnFilter2.selected,this._btnFilter3.selected,this._btnFilter4.selected,this._btnFilter5.selected,this._btnFilter6.selected,this._btnFilter7.selected,this._btnFilter8.selected);
   }
   function get selectable()
   {
      return this._txtChat.selectable;
   }
   function set selectable(bSelectable)
   {
      this._txtChat.selectable = bSelectable;
   }
   function set isDetached(bDetached)
   {
      this._bDetached = bDetached;
      this._btnOpenClose._visible = !bDetached;
   }
   function get isDetached()
   {
      return this._bDetached;
   }
   function open(bOpen)
   {
      if(this._bDetached || bOpen == !this._bOpened)
      {
         return undefined;
      }
      this._btnOpenClose.selected = !bOpen;
      var _loc3_;
      if(bOpen)
      {
         _loc3_ = -1;
      }
      else
      {
         _loc3_ = 1;
      }
      this._txtChat.setSize(this._txtChat.width,this._txtChat.height + _loc3_ * OPEN_OFFSET);
      this._y -= _loc3_ * OPEN_OFFSET;
      this._bOpened = !bOpen;
   }
   function get isAutoScrollingEnabled()
   {
      return this._txtChat.isAutoScrollingEnabled;
   }
   function set isAutoScrollingEnabled(bAutoScrolling)
   {
      this._txtChat.isAutoScrollingEnabled = bAutoScrolling;
   }
   function setText(sText)
   {
      this._txtChat.text = sText;
   }
   function updateSmileysEmotes()
   {
      this._sSmileys.update();
   }
   function hideSmileys(bHide)
   {
      this._sSmileys._visible = !bHide;
      this._bSmileysOpened = !bHide;
      this._btnSmileys.selected = this._bSmileysOpened;
   }
   function showSitDown(bShow)
   {
      this._btnSitDown._visible = bShow;
   }
   function selectFilter(nFilter, bSelect)
   {
      this["_btnFilter" + nFilter].selected = bSelect;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
      this.api.kernel.ChatManager.updateRigth();
   }
   function createChildren()
   {
      var _loc2_ = this.api.lang.getConfigText("CHAT_FILTERS");
      var _loc3_ = 0;
      while(_loc3_ < _loc2_.length)
      {
         if(_loc2_[_loc3_] != 1)
         {
            this["_btnFilter" + (_loc3_ + 1)]._visible = false;
         }
         _loc3_ = _loc3_ + 1;
      }
      // Le canal Évènement de Dofus Retro prend la place du canal Rencontres, qui passe à gauche des autres
      this.attachMovie("Button","_btnFilter10",this.getNextHighestDepth(),{_x:this._btnFilter8._x,_y:this._btnFilter8._y,_width:12,_height:12,backgroundUp:"ButtonCheckUp",backgroundDown:"ButtonCheckDown",icon:"",label:"",toggle:true,selected:false,radio:false,styleName:"EventCheckButton"});
      this._btnFilter8._x = this._btnFilter0._x - 14;
      // Le canal VIP prend sa place : tout le monde le lit, seuls les VIP y écrivent (EMU129-345, EMU129-375)
      if(this.api.datacenter.Player.vipRemainingTime != undefined)
      {
         this.attachMovie("Button","_btnFilter11",this.getNextHighestDepth(),{_x:this._btnFilter8._x,_y:this._btnFilter8._y,_width:12,_height:12,backgroundUp:"ButtonCheckUp",backgroundDown:"ButtonCheckDown",icon:"",label:"",toggle:true,selected:false,radio:false,styleName:"VipCheckButton"});
      }
      // Le canal des admins, encore à gauche, pour les seuls maîtres du jeu (EMU129-376)
      if(this.api.datacenter.Player.isAuthorized)
      {
         this.attachMovie("Button","_btnFilter9",this.getNextHighestDepth(),{_x:this._btnFilter8._x - 14,_y:this._btnFilter8._y,_width:12,_height:12,backgroundUp:"ButtonCheckUp",backgroundDown:"ButtonCheckDown",icon:"",label:"",toggle:true,selected:false,radio:false,styleName:"AdminCheckButton"});
      }
      this.addToQueue({object:this,method:this.addListeners});
      this.hideSmileys(true);
   }
   function addListeners()
   {
      var _loc2_ = [this._btnOpenClose,this._btnSmileys,this._btnSitDown];
      var _loc3_ = 0;
      while(_loc3_ <= dofus.managers.ChatManager.LAST_TYPE)
      {
         if(this["_btnFilter" + _loc3_] != undefined)
         {
            _loc2_.push(this["_btnFilter" + _loc3_]);
            this["_btnFilter" + _loc3_].selected = this.api.datacenter.Basics.chat_type_visible[_loc3_] == true;
            this.api.kernel.ChatManager.setTypeVisible(_loc3_,this["_btnFilter" + _loc3_].selected);
         }
         _loc3_ = _loc3_ + 1;
      }
      _loc3_ = 0;
      while(_loc3_ < _loc2_.length)
      {
         _loc2_[_loc3_].addEventListener("click",this);
         _loc2_[_loc3_].addEventListener("over",this);
         _loc2_[_loc3_].addEventListener("out",this);
         _loc3_ = _loc3_ + 1;
      }
      this._sSmileys.addEventListener("selectSmiley",this);
      this._sSmileys.addEventListener("selectEmote",this);
      this._txtChat.addEventListener("href",this);
      this.api.kernel.ChatManager.setTypeVisible(1,true);
      this.api.kernel.ChatManager.refresh();
   }
   function click(oEvent)
   {
      var _loc3_;
      switch(oEvent.target._name)
      {
         case "_btnSitDown":
            this.api.sounds.events.onBannerChatButtonClick();
            _loc3_ = this.api.lang.getEmoteID("sit");
            if(_loc3_ != undefined)
            {
               this.api.network.Emotes.useEmote(_loc3_);
            }
            return;
         case "_btnSmileys":
            this.api.sounds.events.onBannerChatButtonClick();
            this.hideSmileys(this._bSmileysOpened);
            return;
         case "_btnOpenClose":
            this.api.sounds.events.onBannerChatButtonClick();
            this.open(!oEvent.target.selected);
            return;
         default:
            this.dispatchEvent({type:"filterChanged",filter:Number(oEvent.target._name.substr(10)),selected:oEvent.target.selected});
            return;
      }
   }
   function over(oEvent)
   {
      var _loc3_;
      switch(oEvent.target._name)
      {
         case "_btnSmileys":
            this.gapi.showTooltip(this.api.lang.getText("CHAT_SHOW_SMILEYS"),oEvent.target,-20,{bXLimit:true,bYLimit:false});
            return;
         case "_btnOpenClose":
            this.gapi.showTooltip(this.api.lang.getText("CHAT_SHOW_MORE"),oEvent.target,-33,{bXLimit:true,bYLimit:false});
            return;
         case "_btnSitDown":
            this.gapi.showTooltip(this.api.lang.getText("SITDOWN_TOOLTIP"),oEvent.target,-46,{bXLimit:true,bYLimit:false});
            return;
         default:
            _loc3_ = Number(oEvent.target._name.substr(10));
            this.gapi.showTooltip(this.api.lang.getText("CHAT_TYPE" + _loc3_),oEvent.target,-20,{bXLimit:true,bYLimit:true});
            return;
      }
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
   function selectSmiley(oEvent)
   {
      if(!this.api.datacenter.Player.data.isInMove)
      {
         this.dispatchEvent(oEvent);
         if(this.api.kernel.OptionsManager.getOption("AutoHideSmileys"))
         {
            this.hideSmileys(true);
         }
      }
   }
   function selectEmote(oEvent)
   {
      if(!this.api.datacenter.Player.data.isInMove)
      {
         this.dispatchEvent(oEvent);
         if(this.api.kernel.OptionsManager.getOption("AutoHideSmileys"))
         {
            this.hideSmileys(true);
         }
      }
   }
   function href(oEvent)
   {
      this.dispatchEvent(oEvent);
   }
}
