local s,id=GetID()
Duel.LoadScript("penguin_custom.lua")
local P=PenguinCustom
s.listed_series={P.SET}
function s.initial_effect(c)
 local tg,op=P.target(function(tc) return tc:IsMonster() and tc:IsAbleToHand() end,0,LOCATION_GRAVE,1,1,CATEGORY_TOHAND,P.bounce,HINTMSG_RTOHAND)
 P.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_FLIP,nil,nil,0,nil,tg,op,nil,nil,CATEGORY_TOHAND,EFFECT_FLAG_CARD_TARGET)
 local function f(tc,e,tp)
  if not (P.mon(tc) and tc:IsFaceup() and not tc:IsType(TYPE_TUNER) and tc:IsCanBeSynchroMaterial()) then return false end
  return Duel.IsExistingMatchingCard(function(sc) return sc:IsType(TYPE_SYNCHRO) and sc:IsSynchroSummonable(c,Group.FromCards(c,tc),2,2) end,tp,LOCATION_EXTRA,0,1,nil)
 end
 P.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_HAND,1,id,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and f(chkc,e,tp) end
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.IsExistingTarget(f,tp,LOCATION_MZONE,0,1,nil,e,tp) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_HAND)
 end,function(e,tp)
  local tc=Duel.GetFirstTarget();if not tc or not tc:IsRelateToEffect(e) or not c:IsRelateToEffect(e) then return end
  if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
  local mg=Group.FromCards(c,tc);local g=Duel.GetMatchingGroup(function(sc) return sc:IsSynchroSummonable(c,mg,2,2) end,tp,LOCATION_EXTRA,0,nil)
  if #g>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);Duel.SynchroSummon(tp,g:Select(tp,1,1,nil):GetFirst(),c,mg,2,2) end
 end,function(e,tp) return Duel.IsTurnPlayer(1-tp) and Duel.IsMainPhase() end,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_CARD_TARGET)
end
