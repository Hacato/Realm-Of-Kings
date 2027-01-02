--Recette de Menus (Set Recipe)
local s,id=GetID()
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 c:EnableReviveLimit()
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetProperty(EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_CANNOT_DISABLE)
 e0:SetCode(EFFECT_SPSUMMON_CONDITION)
 e0:SetValue(s.splimit)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_RELEASE|CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_PZONE)
 e1:SetCountLimit(1,id)
 e1:SetCost(s.rcost)
 e1:SetTarget(s.rtg)
 e1:SetOperation(s.rop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_FIELD)
 e2:SetProperty(EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_CANNOT_DISABLE)
 e2:SetCode(EFFECT_SPSUMMON_PROC)
 e2:SetRange(LOCATION_EXTRA)
 e2:SetCondition(s.proccon)
 e2:SetTarget(s.proctg)
 e2:SetOperation(s.procop)
 e2:SetValue(SUMMON_TYPE_RITUAL)
 c:RegisterEffect(e2)
 e0:SetLabelObject(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e3:SetCode(EFFECT_CHANGE_CODE)
 e3:SetRange(LOCATION_HAND)
 e3:SetValue(30243636)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_SINGLE)
 e4:SetCode(EFFECT_ATTACK_ALL)
 e4:SetValue(1)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetDescription(aux.Stringid(id,2))
 e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e5:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e5:SetCode(EVENT_PHASE|PHASE_END)
 e5:SetRange(LOCATION_MZONE)
 e5:SetCountLimit(1)
 e5:SetCondition(function(e,tp) return Duel.IsTurnPlayer(tp) end)
 e5:SetTarget(s.settg)
 e5:SetOperation(s.setop)
 c:RegisterEffect(e5)
end
s.listed_series={SET_NOUVELLES,SET_RECIPE}
s.listed_names={30243636}
function s.splimit(e,se,sp,st)
 local c=e:GetHandler()
 if c:IsLocation(LOCATION_EXTRA) and c:IsFaceup() then
  return (st&SUMMON_TYPE_PENDULUM)==SUMMON_TYPE_PENDULUM or se==e:GetLabelObject()
 end
 return true
end
function s.rcfilter(c)
 return c:IsSetCard(SET_RECIPE) and c:IsAbleToDeckAsCost()
end
function s.rcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.CheckLPCost(tp,50) and Duel.IsExistingMatchingCard(s.rcfilter,tp,LOCATION_HAND|LOCATION_GRAVE,0,1,e:GetHandler()) end
 Duel.PayLPCost(tp,50)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.rcfilter,tp,LOCATION_HAND|LOCATION_GRAVE,0,1,1,e:GetHandler())
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.rfilter(c,e,tp,lv)
 return c:IsSetCard(SET_NOUVELLES) and c:IsType(TYPE_RITUAL) and c:IsMonster() and c:IsLevelBelow(lv)
 and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,false)
end
function s.rescon(g,e,tp,mg)
 local c=e:GetHandler()
 return g:GetSum(Card.GetLevel)<=c:GetOriginalLevel()
  and (#g==1 or not g:IsExists(Card.IsLocation,1,nil,LOCATION_DECK))
  and #g<=Duel.GetLocationCount(tp,LOCATION_MZONE)
  and Duel.IsPlayerCanSpecialSummonCount(tp,#g)
end
function s.rtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 local g=Duel.GetMatchingGroup(s.rfilter,tp,LOCATION_HAND|LOCATION_DECK,0,nil,e,tp,c:GetOriginalLevel())
 if chk==0 then return c:IsReleasable() and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and #g>0 and aux.SelectUnselectGroup(g,e,tp,1,math.min(#g,7),s.rescon,0) end
 Duel.SetOperationInfo(0,CATEGORY_RELEASE,c,1,tp,LOCATION_PZONE)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK)
end
function s.rop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsLocation(LOCATION_PZONE) then return end
 local lv=c:GetOriginalLevel()
 if Duel.Release(c,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)==0 then return end
 local g=Duel.GetMatchingGroup(s.rfilter,tp,LOCATION_HAND|LOCATION_DECK,0,nil,e,tp,lv)
 local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
 if #g==0 or ft<=0 then return end
 local sg=aux.SelectUnselectGroup(g,e,tp,1,math.min(#g,ft,lv),s.rescon,1,tp,HINTMSG_SPSUMMON)
 if #sg==0 then return end
 for tc in aux.Next(sg) do
  tc:SetMaterial(Group.FromCards(c))
  if Duel.SpecialSummonStep(tc,SUMMON_TYPE_RITUAL,tp,tp,false,false,POS_FACEUP) then tc:CompleteProcedure() end
 end
 Duel.SpecialSummonComplete()
end
function s.procfilter(c)
 return (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToGraveAsCost() and c:IsSetCard({SET_NOUVELLES,SET_RECIPE})
end
function s.pair(g,e,tp,mg)
 return g:IsExists(function(c) return c:IsSetCard(SET_NOUVELLES) and g:IsExists(Card.IsSetCard,1,c,SET_RECIPE) end,1,nil)
 and Duel.GetLocationCountFromEx(tp,tp,g,e:GetHandler())>0
end
function s.proccon(e,c)
 if c==nil then return true end
 if not c:IsFaceup() then return false end
 local tp=c:GetControler()
 local g=Duel.GetMatchingGroup(s.procfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,nil)
 return aux.SelectUnselectGroup(g,e,tp,2,2,s.pair,0)
end
function s.proctg(e,tp,eg,ep,ev,re,r,rp,chk,c)
 local g=Duel.GetMatchingGroup(s.procfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,nil)
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,s.pair,1,tp,HINTMSG_TOGRAVE,nil,nil,true)
 if #sg~=2 then return false end
 sg:KeepAlive()
 e:SetLabelObject(sg)
 return true
end
function s.procop(e,tp,eg,ep,ev,re,r,rp,c)
 local g=e:GetLabelObject()
 Duel.SendtoGrave(g,REASON_COST)
 g:DeleteGroup()
end
function s.setfilter(c)
 return c:IsSetCard(SET_RECIPE) and c:IsSpellTrap() and c:IsSSetable()
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
end
function s.setop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
 local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SSet(tp,g) end
end
