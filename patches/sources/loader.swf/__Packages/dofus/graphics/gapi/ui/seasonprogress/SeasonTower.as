// Onglet « Tour des défis » de la fenêtre de Parchomancie : la tour étage par étage, et celui que le joueur choisit.
class dofus.graphics.gapi.ui.seasonprogress.SeasonTower extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _ldrKey;
   var _ldrPicture;
   var _lblFloor;
   var _lstFloors;
   var _nChosen;
   var _txtHint;
   var addToQueue;
   var api;
   var attachMovie;
   var getNextHighestDepth;
   static var CLASS_NAME = "SeasonTower";
   static var UNKNOWN = 0;
   static var KEY_FOUND = 1;
   static var FINISHED = 2;
   static var ROW_HEIGHT = 46;
   static var RIGHT = 246;
   static var RIGHT_WIDTH = 276;
   static var PICTURE_SIZE = 160;
   function SeasonTower()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function destroy()
   {
      this.api.datacenter.Player.SeasonProgress.removeEventListener("floorsChanged",this);
   }
   function createChildren()
   {
      this.attachMovie("Loader","_ldrBackground",this.getNextHighestDepth(),{scaleContent:false,contentPath:dofus.graphics.gapi.ui.SeasonProgress.getArt(this.api,"tower")});
      this.attachMovie("List","_lstFloors",this.getNextHighestDepth(),{_x:8,_y:8,styleName:"SeasonFloorList",cellRenderer:"SeasonFloorItem",rowHeight:ROW_HEIGHT,multipleSelection:false});
      this._lstFloors.setSize(226,ROW_HEIGHT * 5 + 16);
      this._lstFloors.addEventListener("itemSelected",this);
      this.attachMovie("Label","_lblFloor",this.getNextHighestDepth(),{_x:RIGHT + 30,_y:10,styleName:"WhiteLeftBigBoldLabel"});
      this._lblFloor.setSize(RIGHT_WIDTH - 30,20);
      this.attachMovie("Loader","_ldrKey",this.getNextHighestDepth(),{_x:RIGHT - 6,_y:30,scaleContent:false,contentPath:dofus.graphics.gapi.ui.SeasonProgress.getArt(this.api,"gauge1")});
      this.attachMovie("TextArea","_txtHint",this.getNextHighestDepth(),{_x:RIGHT + 30,_y:32,styleName:"WhiteLeftSmallTextArea",multiline:true,wordWrap:true,editable:false,selectable:false});
      this._txtHint.setSize(RIGHT_WIDTH - 30,54);
      this.attachMovie("Loader","_ldrPicture",this.getNextHighestDepth(),{_x:RIGHT + (RIGHT_WIDTH - PICTURE_SIZE) / 2,_y:92,scaleContent:false});
      this._ldrPicture.addEventListener("initialization",this);
      this.addToQueue({object:this,method:this.start});
   }
   function start()
   {
      this.api.datacenter.Player.SeasonProgress.addEventListener("floorsChanged",this);
      this.api.network.Season.askTower();
   }
   function floorsChanged()
   {
      var sStates = this.api.datacenter.Player.SeasonProgress.floors;
      var eaFloors = new ank.utils.ExtendedArray();
      var nCurrent = 0;
      var i = 0;
      while(i < sStates.length)
      {
         var oFloor = this.readFloor(i + 1,Number(sStates.charAt(i)));
         // Le premier pas encore fini : c'est là que le joueur en est
         oFloor.isNext = i == 0 || eaFloors[i - 1].state == FINISHED;
         nCurrent = oFloor.isNext ? i : nCurrent;
         eaFloors.push(oFloor);
         i = i + 1;
      }
      this._lstFloors.dataProvider = eaFloors;
      if(this._nChosen == undefined)
      {
         this._nChosen = nCurrent;
         this._lstFloors.setVPosition(Math.max(0,nCurrent - 2));
      }
      this.showFloor(eaFloors[this._nChosen]);
   }
   // <nom>|<monstre, ou 0>|<dessin du gardien>|<où est sa clé>
   function readFloor(nNumber, nState)
   {
      var aText = this.api.lang.getText("TR2_FLOOR_" + nNumber).split("|");
      var nGfx = Number(aText[1]) == 0 ? aText[2] : this.api.lang.getMonstersText(Number(aText[1])).g;
      return {number:nNumber,state:nState,name:aText[0],picture:dofus.Constants.ARTWORKS_BIG_PATH + nGfx + ".swf",hint:aText[3]};
   }
   function showFloor(oFloor)
   {
      var bKnown = oFloor.state != UNKNOWN;
      this._lblFloor.text = bKnown ? oFloor.name : this.api.lang.getText("TR2_FLOOR_UNKNOWN");
      var sFinder = this.api.datacenter.Player.SeasonProgress.getFinder(oFloor.number);
      this._txtHint.text = sFinder.length > 0 ? this.api.lang.getText("TR2_FLOOR_FINDER",[sFinder]) : bKnown || oFloor.isNext ? oFloor.hint : this.api.lang.getText("TR2_FLOOR_UNKNOWN_HELP");
      this._ldrPicture.contentPath = bKnown ? oFloor.picture : "";
      this._ldrPicture._visible = bKnown;
      this._ldrKey._alpha = bKnown ? 100 : 35;
   }
   function initialization(oEvent)
   {
      dofus.graphics.gapi.ui.SeasonProgress.fitPicture(oEvent.clip,PICTURE_SIZE);
   }
   function itemSelected(oEvent)
   {
      var oFloor = oEvent.row.item;
      if(oFloor != undefined)
      {
         this._nChosen = oFloor.number - 1;
         this.showFloor(oFloor);
      }
   }
}
