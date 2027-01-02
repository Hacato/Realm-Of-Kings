--Winged Nappy Dragneel
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,50000142,50000143)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DESTROY|CATEGORY_DAMAGE)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_SPSUMMON_SUCCESS)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION) end)
 e:SetTarget(s.destg)
 e:SetOperation(s.desop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_NEGATE|CATEGORY_DESTROY)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_CHAINING)
 e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_DAMAGE_CAL)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,id)
 e2:SetCondition(s.negcon)
 e2:SetTarget(s.negtg)
 e2:SetOperation(s.negop)
 c:RegisterEffect(e2)
end
s.material={50000142,50000143}
s.listed_names={50000142,50000143}
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,LOCATION_MZONE)
 g:RemoveCard(e:GetHandler())
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,LOCATION_MZONE)
 g:RemoveCard(e:GetHandler())
 local atks={}
 for tc in g:Iter() do atks[tc]=tc:IsFaceup() and math.max(0,tc:GetAttack()) or math.max(0,tc:GetBaseAttack()) end
 if #g>0 and Duel.Destroy(g,REASON_EFFECT)>0 then
  local dg=Duel.GetOperatedGroup()
  local sum=0
  for tc in dg:Iter() do sum=sum+(atks[tc] or 0) end
  Duel.Damage(1-tp,math.floor(sum/2),REASON_EFFECT)
 end
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
 local ph=Duel.GetCurrentPhase()
 return ph>=PHASE_BATTLE_START and ph<=PHASE_BATTLE and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsSpellTrapEffect() and Duel.IsChainNegatable(ev)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,re:GetHandler(),1,0,0)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
 if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then Duel.Destroy(re:GetHandler(),REASON_EFFECT) end
end
