local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.xyzbase(c,9,2,aux.FilterBoolFunctionEx(Card.IsRace,RACE_SPELLCASTER));W.pendsearch(c,true,W.mon,LOCATION_EXTRA,2,2)
 W.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_MZONE,1,nil) end end,function(e,tp) Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);Duel.Remove(Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_MZONE,1,1,nil),POS_FACEUP,REASON_EFFECT) end,function(e) return c:IsSummonType(SUMMON_TYPE_XYZ) end,nil,CATEGORY_REMOVE,EFFECT_FLAG_DELAY)
 local function sf(tc,e,tp) return W.card(tc) and tc:IsOriginalType(TYPE_MONSTER) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 W.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and W.pzones(tp):IsExists(sf,1,nil,e,tp) end end,function(e,tp)
 local g=W.pzones(tp):Filter(sf,nil,e,tp);if #g==0 or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local tc=g:Select(tp,1,1,nil):GetFirst()
 if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 and c:IsRelateToEffect(e) and W.pfree(tp)>0 and Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true) and tc:IsXyzMonster() and W.rankbase(tc,e,tp,1,false,false) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then W.rankup(e,tp,tc,1,false) end end,nil,nil,CATEGORY_SPECIAL_SUMMON)
 local tg,op=W.summon(LOCATION_DECK|LOCATION_GRAVE);W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,true,tg,op,function() return c:GetOverlayCount()>=2 end,Cost.DetachFromSelf(1),CATEGORY_SPECIAL_SUMMON)
 W.single(c,EFFECT_CANNOT_BE_EFFECT_TARGET,aux.tgoval,function() return c:GetOverlayCount()>=3 end)
 local function f(tc,tp,code) return tc:IsControler(tp) and tc:IsLocation(LOCATION_ONFIELD) and tc:IsFaceup() and W.card(tc) and not tc:IsReason(REASON_REPLACE) and (code~=EFFECT_SEND_REPLACE or tc:GetDestination()==LOCATION_REMOVED) end
 for _,code in ipairs({EFFECT_DESTROY_REPLACE,EFFECT_SEND_REPLACE}) do
 local e=W.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS,code,LOCATION_MZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return c:GetOverlayCount()>=4 and c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT) and eg:IsExists(f,1,nil,tp,code) end
 if Duel.SelectYesNo(tp,aux.Stringid(id,2)) then c:RemoveOverlayCard(tp,1,1,REASON_EFFECT);return true end return false end)
 e:SetValue(function(e,tc) return f(tc,e:GetHandlerPlayer(),code) end) end
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD|LOCATION_GRAVE)>0 end end,function(e,tp) Duel.SendtoDeck(Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD|LOCATION_GRAVE),nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end,function() return c:GetOverlayCount()>=12 and not c:GetOverlayGroup():IsExists(function(tc) return not (W.card(tc) or W.rankspell(tc)) end,1,nil) end,function(e,tp,eg,ep,ev,re,r,rp,chk) local n=c:GetOverlayCount();if chk==0 then return c:CheckRemoveOverlayCard(tp,n,REASON_COST) end;c:RemoveOverlayCard(tp,n,n,REASON_COST) end,CATEGORY_TODECK)
end
