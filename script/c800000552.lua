--Demolition Wyvern Blasthurricane
--Rush-to-TCG implementation: Maren Vale
local s,id=GetID()
local SET=0x801
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_SPSUMMON_PROC)
 e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e1:SetRange(LOCATION_HAND)
 e1:SetCountLimit(1,{id,0})
 e1:SetCondition(s.spcon)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCategory(CATEGORY_TOHAND+CATEGORY_DAMAGE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(s.cost)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
end
s.listed_series={SET}
function s.rel(c,tp) return c:IsSetCard(SET) and c:IsMonster() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) end
function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return Duel.CheckReleaseGroupCost(tp,s.rel,1,1,false,aux.ReleaseCheckMMZ,c,tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
 local g=Duel.SelectReleaseGroupCost(tp,s.rel,1,1,false,aux.ReleaseCheckMMZ,e:GetHandler(),tp)
 if #g==0 then return false end
 g:KeepAlive() e:SetLabelObject(g) return true
end
function s.spop(e,tp)
 local g=e:GetLabelObject()
 Duel.Release(g,REASON_COST)
 g:DeleteGroup()
end
function s.costfilter(c)
 return ((c:IsRace(RACE_WYRM) and c:IsType(TYPE_NORMAL)) or (c:IsMonster() and c:IsSetCard(0x1801))) and c:IsAbleToGraveAsCost()
end
function s.returnfilter(c)
 return c:IsSpellTrap() and c:IsAbleToHand()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local n=math.min(2,Duel.GetMatchingGroupCount(s.returnfilter,tp,0,LOCATION_ONFIELD,nil))
 if chk==0 then return n>0 and Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,n,nil)
 e:SetLabel(Duel.SendtoGrave(g,REASON_COST))
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.returnfilter,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,e:GetLabel(),1-tp,LOCATION_ONFIELD)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)*300)
end
function s.op(e,tp)
 local n=e:GetLabel()
 if n<=0 or Duel.GetMatchingGroupCount(s.returnfilter,tp,0,LOCATION_ONFIELD,nil)<n then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local g=Duel.SelectMatchingCard(tp,s.returnfilter,tp,0,LOCATION_ONFIELD,n,n,nil)
 if #g==n and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
  Duel.BreakEffect()
  local ct=Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)
  if ct>0 then Duel.Damage(1-tp,ct*300,REASON_EFFECT) end
 end
end
