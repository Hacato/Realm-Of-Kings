local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 local function pair(g) return g:GetClassCount(Card.GetCode)==2 end
 local function f2(tc,e,tp,base) return W.mon(tc) and not tc:IsCode(base:GetCode()) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 local function f(tc,e,tp) return tc:IsFaceup() and W.mon(tc) and tc:IsAbleToDeck() and Duel.GetMZoneCount(tp,tc)>=2 and Duel.GetMatchingGroup(f2,tp,LOCATION_DECK,0,nil,e,tp,tc):GetClassCount(Card.GetCode)>=2 end
 local e=W.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) and Duel.IsExistingTarget(f,tp,LOCATION_MZONE,0,1,nil,e,tp) end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,0,1,1,nil,e,tp) end,function(e,tp)
 local tc=Duel.GetFirstTarget();if not tc or not tc:IsRelateToEffect(e) or Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 or Duel.GetLocationCount(tp,LOCATION_MZONE)<2 then return end
 local g=Duel.GetMatchingGroup(f2,tp,LOCATION_DECK,0,nil,e,tp,tc)
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,function(sg) return pair(sg) end,1,tp,HINTMSG_SPSUMMON)
 if #sg==2 and Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)>0 then local es=Effect.CreateEffect(c);es:SetType(EFFECT_TYPE_FIELD);es:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON);es:SetProperty(EFFECT_FLAG_PLAYER_TARGET);es:SetTargetRange(1,0);es:SetTarget(function(e,tc) return not W.xyz(tc) end);es:SetReset(RESET_PHASE|PHASE_END);Duel.RegisterEffect(es,tp) end end,nil,nil,CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
end
