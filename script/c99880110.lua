-- KNSB Overflowing with Delight
local s,id=GetID()
Duel.LoadScript('rok-knsb.lua')
local k=ROK_KNSB
function s.initial_effect(c)
 k.init(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.f(c) return c:IsFaceup() and c:IsAttackPos() and c:IsSetCard(k.SET) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.f(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.f,tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingMatchingCard(Card.IsAttackPos,tp,0,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 Duel.SelectTarget(tp,s.f,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.op(e,tp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not s.f(tc) then return end
 local d=Effect.CreateEffect(c)
 d:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
 d:SetCode(EVENT_DAMAGE)
 d:SetCondition(function(e,p,eg,ep,ev,re,r,rp) return ep==tp and (r&REASON_BATTLE)>0 and (Duel.GetAttacker()==tc or Duel.GetAttackTarget()==tc) end)
 d:SetOperation(function(e,p,eg,ep,ev) tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,ev) end)
 d:SetReset(RESET_PHASE+PHASE_END)
 Duel.RegisterEffect(d,tp)
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
 a:SetCode(EVENT_ATTACK_ANNOUNCE)
 a:SetCondition(function(e) return Duel.GetAttacker()==tc end)
 a:SetOperation(function(e) local n=0 for _,v in ipairs({tc:GetFlagEffectLabel(id)}) do n=n+v end if n>0 then k.changeatk(tc,c,n*2,RESET_PHASE+PHASE_BATTLE) end end)
 a:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
 tc:RegisterEffect(a)
 local g=Duel.GetMatchingGroup(Card.IsAttackPos,tp,0,LOCATION_MZONE,nil)
 local attackers={}
 for ac in aux.Next(g) do table.insert(attackers,ac) end
 local function nextattack()
  if not tc:IsFaceup() or not tc:IsLocation(LOCATION_MZONE) then return nil end
  while #attackers>0 do
   local ac=table.remove(attackers,1)
   if ac:IsFaceup() and ac:IsLocation(LOCATION_MZONE) and not ac:IsImmuneToEffect(e) then return ac end
  end
 end
 local ac=nextattack()
 if ac then
  if #attackers>0 then
   -- The core keeps just one pending damage step per chain. Queue each
   -- subsequent mandatory battle after the preceding chain has completed.
   local q=Effect.CreateEffect(c)
   q:SetDescription(aux.Stringid(id,0))
   q:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
   q:SetCode(EVENT_CHAIN_END)
   q:SetProperty(EFFECT_FLAG_DELAY)
   q:SetCondition(function() return #attackers>0 and tc:IsFaceup() and tc:IsLocation(LOCATION_MZONE) end)
   q:SetOperation(function(e)
    local na=nextattack()
    if #attackers==0 or not na then e:Reset() end
    if na then Duel.CalculateDamage(na,tc,true) end
   end)
   q:SetReset(RESET_PHASE+PHASE_END)
   Duel.RegisterEffect(q,tp)
  end
  Duel.CalculateDamage(ac,tc,true)
 end
end
