class dofus.graphics.gapi.controls.SpouseViewer extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnCompass;
   var _btnJoin;
   var _lblArea;
   var _lblCoordinates;
   var _lblLevel;
   var _lblName;
   var _lblPosition;
   var _lblSpouse;
   var _ldrArtwork;
   var _mcInFight;
   var _oSpouse;
   var _winBg;
   var addToQueue;
   var initialized;
   static var CLASS_NAME = "SpouseViewer";
   function SpouseViewer()
   {
      super();
   }
   function set spouse(oSpouse)
   {
      this._oSpouse = oSpouse;
      if(this.initialized)
      {
         this.updateData();
      }
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
      this.addToQueue({object:this,method:this.initTexts});
      this._mcInFight._visible = false;
   }
   function addListeners()
   {
      this._btnJoin.addEventListener("click",this);
      this._btnCompass.addEventListener("click",this);
      // L'icône de combat propose de regarder le combat, comme dans Dofus Retro (EMU129-144)
      this._mcInFight.onRollOver = function()
      {
         this._parent.gapi.showTooltip(this._parent.api.lang.getText("CLICK_TO_JOIN_AS_SPECTATOR"),this,-20);
      };
      this._mcInFight.onRollOut = function()
      {
         this._parent.gapi.hideTooltip();
      };
      this._mcInFight.onRelease = function()
      {
         this._parent.api.network.GameActions.watchPlayerFight(this._parent._oSpouse.id);
      };
   }
   function initData()
   {
      this.updateData();
   }
   function initTexts()
   {
      this._btnJoin.label = this.api.lang.getText("JOIN_SMALL");
      if(this._oSpouse.isFollow)
      {
         this._btnCompass.label = this.api.lang.getText("STOP_FOLLOW");
      }
      else
      {
         this._btnCompass.label = this.api.lang.getText("FOLLOW");
      }
      this._lblPosition.text = this.api.lang.getText("LOCALISATION");
   }
   function updateData()
   {
      if(this._oSpouse != undefined)
      {
         this._winBg.title = ank.utils.PatternDecoder.combine(this.api.lang.getText("SPOUSE"),this._oSpouse.sex,true);
         this._lblSpouse.text = ank.utils.PatternDecoder.combine(this.api.lang.getText("SPOUSE"),this._oSpouse.sex,true);
         this._lblName.text = this._oSpouse.name;
         this.api.colors.addSprite(this._ldrArtwork,this._oSpouse);
         this._ldrArtwork.contentPath = dofus.Constants.GUILDS_FACES_PATH + this._oSpouse.gfx + ".swf";
         if(this._oSpouse.isConnected && this._lblCoordinates.text != undefined)
         {
            this._mcInFight._visible = this._oSpouse.isInFight;
            this._lblLevel.text = !_global.isNaN(this._oSpouse.level) ? this.api.lang.getText("LEVEL") + " " + this._oSpouse.level : "";
            this._lblArea.text = this.api.kernel.MapsServersManager.getMapName(this._oSpouse.mapID);
            this._lblCoordinates.text = "";
            this._btnJoin.enabled = !this.api.datacenter.Game.isFight;
            this._btnCompass.enabled = true;
         }
         else if(this._lblLevel.text != undefined)
         {
            this._mcInFight._visible = false;
            this._lblLevel.text = "";
            this._lblArea.text = ank.utils.PatternDecoder.combine(this.api.lang.getText("SPOUSE_NOT_CONNECTED"),this._oSpouse.sex,true);
            this._lblCoordinates.text = "";
            this._btnJoin.enabled = false;
            this._btnCompass.enabled = false;
         }
      }
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnJoin:
            if(!this.api.datacenter.Game.isFight)
            {
               this.api.network.Friends.join("S");
            }
            break;
         case this._btnCompass:
            if(this._oSpouse.isConnected)
            {
               if(this._oSpouse.isFollow)
               {
                  this.api.network.Friends.compass(true);
               }
               else
               {
                  this.api.network.Friends.compass(false);
               }
               this._oSpouse.isFollow = !this._oSpouse.isFollow;
               this.initTexts();
            }
         default:
            return;
      }
   }
}
