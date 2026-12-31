--Patissciel Poissonniere
local s,id=GetID()
local cuisine=14283055
function s.initial_effect(c)
 c:EnableReviveLimit()
 Pendulum.AddProcedure(c,false)
 Fusion.AddProcMixN(c,true,true,s.matfilter,2)
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e0:SetCode(EFFECT_SPSUMMON_CONDITION)
 e0:SetValue(s.splimit)
 c:RegisterEffect(e0)
 Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,function(c) return not c:IsSummonType(SUMMON_TYPE_PENDULUM) end)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_PZONE)
 e1:SetCountLimit(1,id)
 e1:SetCondition(function(e,tp) return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)>0 end)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetCondition(function(e) return e:GetHandler():IsSummonLocation(LOCATION_EXTRA) end)
 e2:SetTarget(s.tdtg)
 e2:SetOperation(s.tdop)
 c:RegisterEffect(e2)
end
s.listed_names={cuisine}
s.listed_series={SET_PATISSCIEL,SET_NOUVELLES}
function s.matfilter(c,fc,sumtype,tp)
 return c:IsType(TYPE_PENDULUM|TYPE_RITUAL,fc,sumtype,tp)
end
function s.splimit(e,se,sp,st)
 return not e:GetHandler():IsLocation(LOCATION_EXTRA) or (st&SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION
 or (se and se:GetHandler():IsCode(cuisine))
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 local pc=Duel.GetFieldCard(tp,LOCATION_PZONE,0)
 if pc==c then pc=Duel.GetFieldCard(tp,LOCATION_PZONE,1) end
 if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 if pc and pc:IsLocation(LOCATION_PZONE) and pc:IsSetCard(SET_PATISSCIEL) and not pc:IsCode(id)
 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and pc:IsCanBeSpecialSummoned(e,0,tp,false,false)
 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
  Duel.BreakEffect()
  Duel.SpecialSummon(pc,0,tp,tp,false,false,POS_FACEUP)
 end
end
function s.tdfilter(c)
 return c:IsFaceup() and c:IsMonster() and c:IsSetCard({SET_PATISSCIEL,SET_NOUVELLES}) and not c:IsCode(id) and c:IsAbleToDeck()
end
function s.oppfilter(c) return c:IsAbleToDeck() end
function s.firstfilter(c,tp)
 return s.tdfilter(c) and Duel.IsExistingTarget(s.oppfilter,tp,0,LOCATION_ONFIELD,1,c)
end
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return false end
 if chk==0 then return Duel.IsExistingTarget(s.firstfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g1=Duel.SelectTarget(tp,s.firstfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g2=Duel.SelectTarget(tp,s.oppfilter,tp,0,LOCATION_ONFIELD,1,1,g1)
 g1:Merge(g2)
 Duel.SetOperationInfo(0,CATEGORY_TODECK,g1,2,0,0)
end
function s.resummonfilter(c,e,tp)
 return c:IsLocation(LOCATION_EXTRA) and c:IsType(TYPE_FUSION) and c:IsSetCard(SET_PATISSCIEL)
 and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0 and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
end
function s.tdop(e,tp)
 local g=Duel.GetTargetCards(e)
 if #g==0 then return end
 if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 then
  local sg=Duel.GetOperatedGroup():Filter(s.resummonfilter,nil,e,tp)
  if #sg==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,2)) then return end
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local tc=sg:Select(tp,1,1,nil):GetFirst()
  if tc and Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then tc:CompleteProcedure() end
 end
end
