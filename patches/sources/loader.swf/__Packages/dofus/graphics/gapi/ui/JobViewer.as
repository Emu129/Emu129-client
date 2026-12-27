class dofus.graphics.gapi.ui.JobViewer extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   // Fenêtre « Mes métiers » reprise de Dofus Retro 1.50.2 (EMU129-44) : visuels et comportement du Retro, code
   // réécrit. La fiche du métier est celle du 1.29 (controls.JobViewer), qui a les mêmes onglets à la même place.
   var _btnClose;
   var _eaPlayerJobs;
   var _jvJob;
   var _lblNoJob;
   var _lstJobs;
   var _nSelectedId;
   var _tiSearch;
   var _winBackground;
   var _winJob;
   var addToQueue;
   var api;
   var attachMovie;
   var getNextHighestDepth;
   static var CLASS_NAME = "JobViewer";
   static var LIST_HEIGHT = 336;
   function JobViewer()
   {
      super();
   }
   function init()
   {
      super.init(false,dofus.graphics.gapi.ui.JobViewer.CLASS_NAME);
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   function destroy()
   {
      this._eaPlayerJobs.removeEventListener("modelChanged",this);
      this.gapi.hideTooltip();
   }
   function createChildren()
   {
      this._lblNoJob._visible = false;
      this.addToQueue({object:this,method:this.initList});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
   }
   function initList()
   {
      // Celle du Retro descend sous le bandeau : on garde sept lignes entières au-dessus.
      this._lstJobs.setSize(this._lstJobs.width,dofus.graphics.gapi.ui.JobViewer.LIST_HEIGHT);
      // Le champ texte du TextInput 1.29 fait 40 px de haut et recouvre les premières lignes de la liste :
      // on passe la liste au premier plan pour qu'elle reçoive les clics.
      this._lstJobs.swapDepths(this.getNextHighestDepth());
   }
   function initTexts()
   {
      this._winBackground.title = this.api.lang.getText("MY_JOBS");
      this._lblNoJob.text = this.api.lang.getText("UNKNOW_JOB");
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._lstJobs.addEventListener("itemSelected",this);
      this._tiSearch.addEventListener("change",this);
   }
   function initData()
   {
      this._eaPlayerJobs = this.api.datacenter.Player.Jobs;
      this._eaPlayerJobs.addEventListener("modelChanged",this);
      var _loc2_ = this.sortedJobs()[0];
      this._nSelectedId = _loc2_.id;
      this.updateJobList();
      this.showJob(_loc2_);
   }
   function sortedJobs()
   {
      // Les métiers appris, du plus haut niveau au plus bas, puis les autres par nom
      var _loc2_ = new Array();
      var _loc3_ = this.api.lang.getValueFromSOXtra("J");
      var _loc4_;
      var _loc5_;
      for(var i in _loc3_)
      {
         _loc4_ = Number(i);
         if(_loc3_[i].g >= 1)
         {
            _loc5_ = this._eaPlayerJobs.findFirstItem("id",_loc4_);
            _loc2_.push(_loc5_.index != -1 ? _loc5_.item : new dofus.datacenter.Job(_loc4_));
         }
      }
      _loc2_.sort(this.compareJobs);
      return _loc2_;
   }
   function compareJobs(oFirst, oSecond)
   {
      var _loc3_ = oFirst.level == undefined ? 0 : oFirst.level;
      var _loc4_ = oSecond.level == undefined ? 0 : oSecond.level;
      if(_loc3_ != _loc4_)
      {
         return _loc4_ - _loc3_;
      }
      if(_loc3_ > 0 && oFirst.xp != oSecond.xp)
      {
         return oSecond.xp - oFirst.xp;
      }
      if(oFirst.name == oSecond.name)
      {
         return 0;
      }
      return oFirst.name >= oSecond.name ? 1 : -1;
   }
   function searchKey(sText)
   {
      // Sans accents ni majuscules : « bucheron » trouve « Bûcheron »
      return new ank.utils.ExtendedString(sText.toLowerCase()).replace(["é","è","ê","à","â","î","ô","û","ç"],["e","e","e","a","a","i","o","u","c"]);
   }
   function updateJobList()
   {
      var _loc2_ = this._tiSearch.text == undefined ? "" : this.searchKey(this._tiSearch.text);
      var _loc3_ = this.sortedJobs();
      var _loc4_ = new ank.utils.ExtendedArray();
      var _loc5_ = -1;
      var _loc6_ = 0;
      while(_loc6_ < _loc3_.length)
      {
         if(_loc2_ == "" || this.searchKey(_loc3_[_loc6_].name).indexOf(_loc2_) != -1)
         {
            if(_loc3_[_loc6_].id == this._nSelectedId)
            {
               _loc5_ = _loc4_.length;
            }
            _loc4_.push(_loc3_[_loc6_]);
         }
         _loc6_ = _loc6_ + 1;
      }
      this._lstJobs.dataProvider = _loc4_;
      this._lstJobs.selectedIndex = _loc5_;
   }
   function showJob(oJob)
   {
      if(oJob.level == undefined && this._jvJob != undefined && this._eaPlayerJobs.findFirstItem("id",oJob.id).index != -1)
      {
         // Le serveur envoie les compétences puis le niveau : la fiche attend le niveau, sans revenir au premier onglet
         return undefined;
      }
      var _loc3_ = oJob.level != undefined;
      this._lblNoJob._visible = !_loc3_;
      if(!_loc3_)
      {
         this._jvJob.removeMovieClip();
         this._jvJob = undefined;
         return undefined;
      }
      if(this._jvJob == undefined)
      {
         this._jvJob = this.attachMovie("JobViewer","_jvJob",this.getNextHighestDepth(),{_x:this._winJob._x,_y:this._winJob._y});
      }
      this._jvJob.job = oJob;
   }
   function modelChanged(oEvent)
   {
      this.updateJobList();
      var _loc3_ = this._eaPlayerJobs.findFirstItem("id",this._nSelectedId);
      this.showJob(_loc3_.index != -1 ? _loc3_.item : undefined);
   }
   function itemSelected(oEvent)
   {
      this._nSelectedId = oEvent.row.item.id;
      this.showJob(oEvent.row.item);
   }
   function change(oEvent)
   {
      this.updateJobList();
   }
   function click(oEvent)
   {
      if(oEvent.target._name == "_btnClose")
      {
         this.callClose();
      }
   }
}
