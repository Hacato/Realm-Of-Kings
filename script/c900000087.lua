--Codebreaker Dragon, Gladius Type Talker
local s,id=GetID()
function s.initial_effect(c)
  Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsType,TYPE_EFFECT),2,nil,s.lcheck)
  c:EnableReviveLimit()
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
  e1:SetRange(LOCATION_MZONE)
  e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
  e1:SetValue(1)
  c:RegisterEffect(e1)
  local e2=Effect.CreateEffect(c)
  e2:SetType(EFFECT_TYPE_SINGLE)
  e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
  e2:SetRange(LOCATION_MZONE)
  e2:SetCode(EFFECT_UPDATE_ATTACK)
  e2:SetValue(s.atkval)
  c:RegisterEffect(e2)
  --While a face-up, non-negated copy is present, suppress active Battle Phase prohibitions/skips.
  --Do not remove ordinary OATH costs or effects preventing attacks, the first-turn rule, or whole-turn skips.
  local e3=Effect.CreateEffect(c)
  e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
  e3:SetRange(LOCATION_MZONE)
  e3:SetCode(EVENT_ADJUST)
  e3:SetOperation(s.adjust)
  c:RegisterEffect(e3)
  local e4=e3:Clone()
  e4:SetCode(EVENT_CHAIN_SOLVED)
  c:RegisterEffect(e4)
  --At the start of your Battle Phase, destroy up to two monsters.
  local e5=Effect.CreateEffect(c)
  e5:SetDescription(aux.Stringid(id,0))
  e5:SetCategory(CATEGORY_DESTROY)
  e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
  e5:SetCode(EVENT_PHASE|PHASE_BATTLE_START)
  e5:SetRange(LOCATION_MZONE)
  e5:SetCountLimit(1,id)
  e5:SetCondition(s.descon)
  e5:SetTarget(s.destg)
  e5:SetOperation(s.desop)
  c:RegisterEffect(e5)
end
s.listed_series={0x13c}
function s.lcheck(g,lc,sumtype,tp)
  return g:IsExists(Card.IsSetCard,1,nil,0x13c,lc,sumtype,tp)
end
s.wrapped=setmetatable({},{__mode='k'})
function s.atkval(e,c)
  return math.min(3,Duel.GetMatchingGroupCount(Card.IsMonster,c:GetControler(),LOCATION_GRAVE,0,nil))*700
end
function s.active(c)
  return c:IsFaceup() and c:IsCode(id) and not c:IsDisabled() and not c:IsStatus(STATUS_BATTLE_DESTROYED)
end
function s.adjust(e,tp,eg,ep,ev,re,r,rp)
  if not s.active(e:GetHandler()) then return end
  for p=0,1 do
    for _,code in ipairs({EFFECT_SKIP_BP,EFFECT_CANNOT_BP}) do
      for _,te in ipairs({Duel.GetPlayerEffect(p,code)}) do
        if not s.wrapped[te] and not te:IsHasProperty(EFFECT_FLAG_OATH) then
          s.wrapped[te]=true
          local old=te:GetCondition()
          te:SetCondition(function(x,...)
            if Duel.IsExistingMatchingCard(s.active,0,LOCATION_MZONE,LOCATION_MZONE,1,nil) then return false end
            return not old or old(x,...)
          end)
        end
      end
    end
  end
end
function s.descon(e,tp,eg,ep,ev,re,r,rp)
  return Duel.IsTurnPlayer(tp)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
  local ct=math.min(2,Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE))
  if chk==0 then return ct>0 end
  local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
  Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,1-tp,LOCATION_MZONE)
  Duel.SetChainLimit(function(e,ep,tp) return tp==ep end)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
  local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
  local ct=math.min(2,#g)
  if ct>0 then
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    local sg=g:Select(tp,1,ct,nil)
    Duel.Destroy(sg,REASON_EFFECT)
  end
end
