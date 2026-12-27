class dofus.utils.DocumentLayout
{
   // Mise en page des documents (EMU129-158) : l'image d'une page est posée à part, le texte se range à côté puis dessous.
   // Ruffle ne sait pas afficher une image dans un champ de texte, et les champs du client débordent du papier.
   static var IMAGE_MARGIN = 10;
   static var LINE_SIZE = 9;
   function DocumentLayout()
   {
   }
   static function show(mcOwner, txtField, sHtml, ssStyle, nWidth, nHeight)
   {
      // Ruffle donne aux fins de paragraphe la taille d'origine du champ, 40 pour un avis : de grands blancs
      var _loc27_ = txtField.getNewTextFormat();
      _loc27_.size = dofus.utils.DocumentLayout.LINE_SIZE;
      txtField.setNewTextFormat(_loc27_);
      var _loc8_ = sHtml.indexOf("<img");
      if(_loc8_ == -1)
      {
         dofus.utils.DocumentLayout.fill(txtField,sHtml,ssStyle,nWidth,nHeight);
         return undefined;
      }
      var _loc9_ = sHtml.indexOf(">",_loc8_);
      var _loc10_ = sHtml.substring(_loc8_,_loc9_ + 1);
      var _loc11_ = Number(dofus.utils.DocumentLayout.attribute(_loc10_,"width"));
      var _loc12_ = Number(dofus.utils.DocumentLayout.attribute(_loc10_,"height"));
      var _loc13_ = dofus.utils.DocumentLayout.attribute(_loc10_,"align");
      var _loc14_ = sHtml.substring(0,_loc8_);
      var _loc15_ = sHtml.substr(_loc9_ + 1);
      var _loc16_ = nWidth - _loc11_ - dofus.utils.DocumentLayout.IMAGE_MARGIN;
      var _loc17_ = txtField._x;
      var _loc18_ = txtField._y;
      var _loc19_ = dofus.utils.DocumentLayout.addField(mcOwner,txtField);
      var _loc20_;
      if(_loc16_ < nWidth / 3)
      {
         // Image aussi large que la page : ce qui la précède au-dessus, la suite dessous
         _loc20_ = _loc14_.lastIndexOf("<p");
         var _loc21_ = 0;
         if(_loc20_ > 0)
         {
            dofus.utils.DocumentLayout.fill(txtField,_loc14_.substring(0,_loc20_),ssStyle,nWidth,nHeight);
            _loc21_ = txtField.textHeight + 5;
         }
         else
         {
            txtField._visible = false;
         }
         // Sous un titre de chapitre, l'image rapetisse pour rester sur la page
         var _loc28_ = Math.min(1,(nHeight - _loc21_) / _loc12_);
         _loc11_ *= _loc28_;
         _loc12_ *= _loc28_;
         dofus.utils.DocumentLayout.addImage(mcOwner,_loc10_,_loc17_ + Math.max(0,(nWidth - _loc11_) / 2),_loc18_ + _loc21_,_loc11_,_loc12_);
         _loc19_._y = _loc18_ + _loc21_ + _loc12_ + 5;
         dofus.utils.DocumentLayout.fill(_loc19_,_loc14_.substr(Math.max(0,_loc20_)) + _loc15_,ssStyle,nWidth,nHeight - _loc21_ - _loc12_ - 5);
         return undefined;
      }
      var _loc22_ = _loc13_ == "left";
      dofus.utils.DocumentLayout.addImage(mcOwner,_loc10_,!_loc22_ ? _loc17_ + nWidth - _loc11_ : _loc17_,_loc18_,_loc11_,_loc12_);
      if(_loc22_)
      {
         txtField._x = _loc17_ + _loc11_ + dofus.utils.DocumentLayout.IMAGE_MARGIN;
      }
      // Les paragraphes qui tiennent à côté de l'image, puis les autres sur toute la largeur
      var _loc23_ = (_loc14_ + _loc15_).split("</p>");
      var _loc24_ = "";
      var _loc25_ = 0;
      while(_loc25_ < _loc23_.length)
      {
         dofus.utils.DocumentLayout.fill(txtField,_loc24_ + _loc23_[_loc25_] + "</p>",ssStyle,_loc16_,nHeight);
         if(txtField.textHeight > _loc12_ && _loc25_ > 0)
         {
            break;
         }
         _loc24_ += _loc23_[_loc25_] + "</p>";
         _loc25_ = _loc25_ + 1;
      }
      dofus.utils.DocumentLayout.fill(txtField,_loc24_,ssStyle,_loc16_,nHeight);
      if(_loc25_ < _loc23_.length)
      {
         var _loc26_ = Math.max(txtField.textHeight,_loc12_) + 5;
         _loc19_._y = _loc18_ + _loc26_;
         dofus.utils.DocumentLayout.fill(_loc19_,_loc23_.slice(_loc25_).join("</p>"),ssStyle,nWidth,nHeight - _loc26_);
      }
   }
   static function fill(txtField, sHtml, ssStyle, nWidth, nHeight)
   {
      txtField._width = nWidth;
      txtField._height = nHeight;
      txtField.styleSheet = ssStyle;
      txtField.htmlText = sHtml;
   }
   static function addField(mcOwner, txtModel)
   {
      mcOwner.createTextField("_txtMore",mcOwner.getNextHighestDepth(),txtModel._x,txtModel._y,10,10);
      var _loc4_ = mcOwner._txtMore;
      _loc4_.wordWrap = true;
      _loc4_.multiline = true;
      _loc4_.html = true;
      _loc4_.selectable = false;
      _loc4_.setNewTextFormat(txtModel.getNewTextFormat());
      _loc4_.embedFonts = true;
      return _loc4_;
   }
   static function addImage(mcOwner, sTag, nX, nY, nWidth, nHeight)
   {
      var _loc8_ = mcOwner.createEmptyMovieClip("_mcImage",mcOwner.getNextHighestDepth());
      _loc8_._x = nX;
      _loc8_._y = nY;
      var _loc9_ = _loc8_.createEmptyMovieClip("_mcContent",1);
      var _loc10_ = new MovieClipLoader();
      var _loc11_ = new Object();
      _loc11_.onLoadInit = function(mcLoaded)
      {
         mcLoaded._width = nWidth;
         mcLoaded._height = nHeight;
      };
      _loc10_.addListener(_loc11_);
      mcOwner._mclImage = _loc10_;
      _loc10_.loadClip(dofus.utils.DocumentLayout.attribute(sTag,"src"),_loc9_);
   }
   static function attribute(sTag, sName)
   {
      var _loc4_ = sTag.indexOf(" " + sName + "=");
      if(_loc4_ == -1)
      {
         return "";
      }
      var _loc5_ = _loc4_ + sName.length + 2;
      return sTag.substring(_loc5_ + 1,sTag.indexOf(sTag.charAt(_loc5_),_loc5_ + 1));
   }
}
