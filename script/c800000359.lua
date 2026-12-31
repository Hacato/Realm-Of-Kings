--Shiranui, the Icy Mayakashi Blade
local s,id=GetID()
local canonical=800000359
function s.initial_effect(c)
 c:SetUniqueOnField(1,0,canonical)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(canonical,0))
 e1:SetCategory(CATEGORY_DESTROY|CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_HAND|LOCATION_GRAVE)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e1:SetCountLimit(1,canonical)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(canonical,1))
 e2:SetCategory(CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,{canonical,1})
 e2:SetTarget(s.syntg)
 e2:SetOperation(s.synop)
 c:RegisterEffect(e2)
end
s.listed_series={SET_MAYAKASHI,SET_SHIRANUI}
function s.desfilter(c)
 return c:IsFaceup() and c:IsRace(RACE_ZOMBIE) and not c:IsCode(canonical,800000360)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.desfilter(chkc) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
 and Duel.IsExistingTarget(s.desfilter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,s.desfilter,tp,LOCATION_MZONE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,e:GetHandler():GetLocation())
end
function s.spop(e,tp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)>0 and c:IsRelateToEffect(e) then
  Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
 end
end
function s.synfilter(c,e,tp,lv)
 return c:IsType(TYPE_SYNCHRO) and c:IsRace(RACE_ZOMBIE) and c:IsLevel(lv)
 and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0 and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
end
function s.tdfilter(c,e,tp,lv)
 return c:IsFaceup() and c:IsMonster() and c:HasLevel() and c:IsSetCard({SET_MAYAKASHI,SET_SHIRANUI}) and c:IsAbleToDeck()
 and Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,lv+c:GetLevel())
end
function s.syntg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local c=e:GetHandler()
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE|LOCATION_REMOVED) and s.tdfilter(chkc,e,tp,c:GetLevel()) end
 if chk==0 then return Duel.IsExistingTarget(s.tdfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,e,tp,c:GetLevel()) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectTarget(tp,s.tdfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,e,tp,c:GetLevel())
 Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.synop(e,tp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if not c:IsFaceup() or not c:IsRelateToEffect(e) or not tc:IsRelateToEffect(e) then return end
 local lv=c:GetLevel()+tc:GetLevel()
 if Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_DECK|LOCATION_EXTRA) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sc=Duel.SelectMatchingCard(tp,s.synfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,lv):GetFirst()
 if sc and Duel.SpecialSummon(sc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then sc:CompleteProcedure() end
end
