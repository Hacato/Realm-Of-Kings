local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 local function f(tc) return tc:IsFaceup() and W.xyz(tc) and tc:GetMaterial():IsExists(Card.IsMonster,1,nil) end
 local e=W.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and f(chkc) end
  if chk==0 then return Duel.IsExistingTarget(f,tp,LOCATION_MZONE,0,1,nil) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,0,1,1,nil)
 end,function(e,tp)
  local tc=Duel.GetFirstTarget();if not tc or not tc:IsRelateToEffect(e) then return end
  local mat=tc:GetMaterial();local n=tc:GetOverlayCount()
  if n>0 then tc:RemoveOverlayCard(tp,n,n,REASON_EFFECT) end
  local g=mat:Filter(aux.NecroValleyFilter(function(x) return x:IsLocation(LOCATION_GRAVE) and x:IsCanBeSpecialSummoned(e,0,tp,false,false) end),nil)
  local ft=Duel.GetLocationCount(tp,LOCATION_MZONE);if ft<=0 or #g==0 then return end
  if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft=math.min(ft,1) end
  if #g>ft then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);g=g:Select(tp,ft,ft,nil) end
  if Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 and Duel.IsExistingMatchingCard(Card.IsXyzSummonable,tp,LOCATION_EXTRA,0,1,nil,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local sc=Duel.SelectMatchingCard(tp,Card.IsXyzSummonable,tp,LOCATION_EXTRA,0,1,1,nil,nil):GetFirst();if sc then Duel.XyzSummon(tp,sc,nil) end end
 end,nil,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_CARD_TARGET);e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
end
