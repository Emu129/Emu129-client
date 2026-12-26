class dofus.utils.Api extends Object
{
   var _oColors;
   var _oConfig;
   var _oDatacenter;
   var _oGfx;
   var _oKernel;
   var _oLang;
   var _oNetwork;
   var _oSounds;
   var _oUI;
   var _oRightClick;
   static var _oLastInstance;
   function Api()
   {
      super();
      _oLastInstance = this;
   }
   static function getInstance()
   {
      return _oLastInstance;
   }
   function get config()
   {
      return this._oConfig;
   }
   function get kernel()
   {
      return this._oKernel;
   }
   function get datacenter()
   {
      return this._oDatacenter;
   }
   function get network()
   {
      return this._oNetwork;
   }
   function get gfx()
   {
      return this._oGfx;
   }
   function get ui()
   {
      return this._oUI;
   }
   function get sounds()
   {
      return this._oSounds;
   }
   function get lang()
   {
      return this._oLang;
   }
   function get colors()
   {
      return this._oColors;
   }
   function initialize()
   {
      this._oConfig = _global.CONFIG;
      // Pack Remastered / Classique (EMU129-83) : choisit les fichiers de décors et de sons avant qu'ils soient chargés
      dofus.managers.OptionsManager.applyAssetsPack();
      this._oLang = new dofus.utils.DofusTranslator();
      this._oUI = dofus.DofusCore.getClip().GAPI;
      this._oUI.api = this;
      this._oKernel = new dofus.Kernel(this);
      this._oSounds = dofus.sounds.AudioManager.getInstance();
      _global.SOMA = this._oSounds;
      this._oDatacenter = new dofus.datacenter.Datacenter(this);
      this._oNetwork = new dofus.aks.Aks(this);
      this._oGfx = dofus.DofusCore.getClip().BATTLEFIELD;
      if(this._oConfig.isStreaming && this._oConfig.streamingMethod == "explod")
      {
         this._oGfx.initialize(this._oDatacenter,dofus.Constants.OBJECTS_LIGHT_FILE,dofus.Constants.OBJECTS_LIGHT_FILE,dofus.Constants.ACCESSORIES_PATH,this);
      }
      else
      {
         this._oGfx.initialize(this._oDatacenter,dofus.Constants.GROUND_FILE,dofus.Constants.OBJECTS_FILE,dofus.Constants.ACCESSORIES_PATH,this);
      }
      this._oColors = _global.GAC;
      this._oConfig.languages = this._oLang.getConfigText("LANGUAGES_LIST");
      this._oRightClick = new ank.gapi.controls.RightClick(this,dofus.DofusCore.getInstance().getTemporaryContainer());
   }
   function checkFileSize(sFile, nCheckID)
   {
      var _loc3_ = new Object();
      var ref = this;
      _loc3_.onLoadComplete = function(mc, httpStatus)
      {
         ref.onFileCheckFinished(true,mc.getBytesTotal(),nCheckID);
         mc.removeMovieClip();
      };
      _loc3_.onLoadError = function(mc, errorCode, httpStatus)
      {
         ref.onFileCheckFinished(false,mc.getBytesLoaded(),nCheckID);
         mc.removeMovieClip();
      };
      var _loc4_ = dofus.DofusCore.getInstance().getTemporaryContainer();
      var _loc5_ = _loc4_.createEmptyMovieClip("FC" + nCheckID,_loc4_.getNextHighestDepth());
      var _loc6_ = new MovieClipLoader();
      _loc6_.addListener(_loc3_);
      _loc6_.loadClip(sFile,_loc5_);
   }
   function onFileCheckFinished(bSuccess, nFileSize, nCheckID)
   {
      this.network.Basics.fileCheckAnswer(nCheckID,!bSuccess ? -1 : nFileSize);
   }
}
