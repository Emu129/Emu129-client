// Un étage de la tour dans sa liste : son numéro, sa clé, sa porte, une coche une fois fini, et ce qui l'habite s'il est connu.
class dofus.graphics.gapi.ui.seasonprogress.SeasonFloorItem extends ank.gapi.core.UIBasicComponent
{
   var _ldrDoor;
   var _ldrKey;
   var _ldrPicture;
   var _lblNumber;
   var _lblUnknown;
   var _mcBoxes;
   var _mcMark;
   var _mcList;
   var attachMovie;
   var createEmptyMovieClip;
   var drawRoundRect;
   static var BOX_COLOR = 9142649;
   static var BOX_BORDER = 13418161;
   static var DONE_COLOR = 3917850;
   static var MISSING_COLOR = 14820892;
   static var DOORS = 3;
   static var NUMBER_X = 8;
   static var KEY_X = 46;
   static var MARK_X = 146;
   static var BOX_Y = 13;
   static var BOX_SIZE = 21;
   static var PICTURE_X = 172;
   static var PICTURE_SIZE = 38;
   function SeasonFloorItem()
   {
      super();
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this.attachMovie("Loader","_ldrDoor",10,{scaleContent:false});
      this._mcBoxes = this.createEmptyMovieClip("_mcBoxes",20);
      this.attachMovie("Label","_lblNumber",30,{_x:NUMBER_X,_y:BOX_Y + 1,styleName:"WhiteCenterSmallBoldLabel"});
      this._lblNumber.setSize(BOX_SIZE,18);
      this.attachMovie("Loader","_ldrKey",40,{_x:KEY_X + 2,_y:BOX_Y + 2,scaleContent:true});
      this._ldrKey.setSize(BOX_SIZE - 4,BOX_SIZE - 4);
      this._mcMark = this.createEmptyMovieClip("_mcMark",50);
      this.attachMovie("Loader","_ldrPicture",60,{_x:PICTURE_X + 2,_y:6,scaleContent:false});
      this._ldrPicture.addEventListener("initialization",this);
      this.attachMovie("Label","_lblUnknown",70,{_x:PICTURE_X,_y:13,styleName:"WhiteCenterBigBoldLabel"});
      this._lblUnknown.setSize(PICTURE_SIZE,22);
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      this._mcBoxes.clear();
      this._mcMark.clear();
      if(!bUsed)
      {
         if(this._lblNumber.text != undefined)
         {
            this._lblNumber.text = "";
            this._lblUnknown.text = "";
            this._ldrDoor.contentPath = "";
            this._ldrKey.contentPath = "";
            this._ldrPicture.contentPath = "";
         }
         return undefined;
      }
      var oApi = _global.API;
      var bKnown = oItem.state != dofus.graphics.gapi.ui.seasonprogress.SeasonTower.UNKNOWN;
      this._ldrDoor.contentPath = dofus.graphics.gapi.ui.SeasonProgress.getArt(oApi,"floor" + (oItem.number * 7 % 5) % DOORS);
      this._ldrKey.contentPath = dofus.graphics.gapi.ui.SeasonProgress.getArt(oApi,"gauge1");
      this._ldrKey._alpha = bKnown ? 100 : 30;
      this._lblNumber.text = oItem.number;
      this._lblUnknown.text = bKnown ? "" : "?";
      this._ldrPicture.contentPath = bKnown ? oItem.picture : "";
      this.drawBox(NUMBER_X,BOX_Y,BOX_SIZE,80);
      this.drawBox(KEY_X,BOX_Y,BOX_SIZE,bKnown ? 90 : 45);
      this.drawBox(MARK_X,BOX_Y,BOX_SIZE,90);
      this.drawBox(PICTURE_X,4,PICTURE_SIZE,90);
      this.drawMark(oItem.state == dofus.graphics.gapi.ui.seasonprogress.SeasonTower.FINISHED);
   }
   function initialization(oEvent)
   {
      dofus.graphics.gapi.ui.SeasonProgress.fitPicture(oEvent.clip,PICTURE_SIZE - 4);
   }
   function drawBox(nX, nY, nSize, nAlpha)
   {
      this.drawRoundRect(this._mcBoxes,nX,nY,nSize,nSize,4,BOX_BORDER,nAlpha);
      this.drawRoundRect(this._mcBoxes,nX + 1,nY + 1,nSize - 2,nSize - 2,3,BOX_COLOR,nAlpha);
   }
   function drawMark(bDone)
   {
      this._mcMark.lineStyle(4,bDone ? DONE_COLOR : MISSING_COLOR,100);
      this._mcMark.moveTo(MARK_X + 5,BOX_Y + (bDone ? 11 : 5));
      if(bDone)
      {
         this._mcMark.lineTo(MARK_X + 9,BOX_Y + 15);
         this._mcMark.lineTo(MARK_X + 16,BOX_Y + 5);
      }
      else
      {
         this._mcMark.lineTo(MARK_X + 16,BOX_Y + 16);
         this._mcMark.moveTo(MARK_X + 16,BOX_Y + 5);
         this._mcMark.lineTo(MARK_X + 5,BOX_Y + 16);
      }
   }
}
