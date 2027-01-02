--Dragon Slayer - Natsu
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,function(c) return not c:IsType(TYPE_TOKEN) end,2,2,s.lcheck)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 e:SetValue(1)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_LVCHANGE)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1)
 e1:SetTarget(s.lvtg)
 e1:SetOperation(s.lvop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_DAMAGE)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_DAMAGE_STEP_END)
 e2:SetCountLimit(1,id)
 e2:SetCondition(s.damcon)
 e2:SetTarget(s.damtg)
 e2:SetOperation(s.damop)
 c:RegisterEffect(e2)
end
function s.lcheck(g,lc)
 return g:GetClassCount(Card.GetRace)==1
end
function s.lvfilter(c)
 return c:IsFaceup() and c:HasLevel() and c:GetLevel()~=1
end
function s.lvtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():GetLinkedGroup():IsExists(s.lvfilter,1,nil) end
end
function s.lvop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 local g=c:GetLinkedGroup():Filter(s.lvfilter,nil)
 for tc in g:Iter() do
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_CHANGE_LEVEL)
  e1:SetValue(1)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(e1)
 end
end
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
 local bc=e:GetHandler():GetBattleTarget()
 return bc and (bc:IsControler(1-tp) or bc:GetPreviousControler()==1-tp)
end
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local bc=e:GetHandler():GetBattleTarget()
 local atk=bc:IsRelateToBattle() and bc:GetAttack() or bc:GetPreviousAttackOnField()
 Duel.SetTargetPlayer(1-tp)
 Duel.SetTargetParam(math.max(0,atk))
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,math.max(0,atk))
end
function s.damop(e,tp,eg,ep,ev,re,r,rp)
 local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
 Duel.Damage(p,d,REASON_EFFECT)
end
