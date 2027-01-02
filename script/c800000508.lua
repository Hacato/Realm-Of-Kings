--Conduction Warrior Alchemicalize Suirai
--Original creator supplied card; TCG implementation: Maren Vale
local s,id=GetID()
local CHEM=0x1a05
local R=RACE_PYRO|RACE_AQUA|RACE_THUNDER
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,aux.FilterBoolFunctionEx(Card.IsRace,RACE_AQUA),aux.FilterBoolFunctionEx(Card.IsRace,RACE_THUNDER))
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_ATKCHANGE)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCountLimit(1,id)
 e1:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION) end)
 e1:SetCost(s.atkcost)
 e1:SetTarget(s.atktg)
 e1:SetOperation(s.atkop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_HANDES)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(s.discost)
 e2:SetTarget(s.distg)
 e2:SetOperation(s.disop)
 c:RegisterEffect(e2)
end
s.listed_series={CHEM}
function s.atkcheck(g,e,tp,mg) return g:IsExists(Card.IsMonster,1,nil) end
function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,nil)
 if chk==0 then return #g>=3 and aux.SelectUnselectGroup(g,e,tp,3,3,s.atkcheck,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,3,3,s.atkcheck,1,tp,HINTMSG_TOGRAVE)
 local ct=sg:Filter(Card.IsMonster,nil):GetSum(Card.GetLevel)*300
 local dg=sg:Filter(function(c) return c:IsMonster() and c:IsRace(R) end,nil)
 local prot=(#dg==3 and dg:CheckDifferentPropertyBinary(function(c) return c:GetRace()&R end)) and 1 or 0
 Duel.SendtoGrave(sg,REASON_COST)
 e:SetLabel(ct,prot)
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
end
function s.atkop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local ct,prot=e:GetLabel()
 local reset=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_SELF_TURN|RESET_OPPO_TURN
 local n=Duel.IsTurnPlayer(1-tp) and 3 or 2
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(ct)
 e1:SetReset(reset,n)
 c:RegisterEffect(e1)
 if prot==1 then
  local e2=Effect.CreateEffect(c)
  e2:SetType(EFFECT_TYPE_SINGLE)
  e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
  e2:SetValue(function(e,re,rp) return rp==1-tp end)
  e2:SetReset(reset,n)
  c:RegisterEffect(e2)
 end
end
function s.rmfilter(c) return c:IsSetCard(CHEM) and c:IsMonster() and c:IsAbleToRemoveAsCost() end
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,0,2,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 Duel.Remove(Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,0,2,2,nil),POS_FACEUP,REASON_COST)
end
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0 end
 Duel.SetOperationInfo(0,CATEGORY_HANDES,nil,0,1-tp,1)
end
function s.disop(e,tp)
 local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
 if #g>0 then Duel.SendtoGrave(g:RandomSelect(tp,1),REASON_EFFECT|REASON_DISCARD) end
end
