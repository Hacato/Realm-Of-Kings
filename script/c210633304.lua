--Puella Magi Mami Tomoe
Duel.LoadScript("puella-second.lua")
local s,id=GetID()
local P=PuellaSecond
s.counter_place_list={COUNTER_SPELL,0x1901}
s.listed_names={id}
s.listed_series={0xf72}
function s.initial_effect(c)
 P.Base(c,id,3,2,300)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_ATTACK_ANNOUNCE) e:SetRange(LOCATION_PZONE)
 e:SetCondition(function(e,tp) local a=Duel.GetAttacker();return a and a:IsControler(1-tp) end)
 e:SetCost(P.OneCounter)
 e:SetOperation(function(e) if e:GetHandler():IsRelateToEffect(e) then Duel.NegateAttack() end end)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_QUICK_O) e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetRange(LOCATION_MZONE) e2:SetCountLimit(1)
 e2:SetCategory(CATEGORY_COUNTER|CATEGORY_POSITION)
 e2:SetCost(s.rbcost) e2:SetOperation(s.rbop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_FIELD) e3:SetCode(EFFECT_UPDATE_DEFENSE)
 e3:SetRange(LOCATION_MZONE) e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
 e3:SetTarget(s.ribbon) e3:SetValue(function(e,tc) return -math.max(0,tc:GetBaseDefense()) end)
 c:RegisterEffect(e3)
 local e4=e3:Clone()
 e4:SetCode(EFFECT_SET_POSITION) e4:SetValue(POS_FACEUP_DEFENSE)
 c:RegisterEffect(e4)
end
function s.ribbon(e,c) return c:IsFaceup() and not c:IsType(TYPE_LINK) and c:GetCounter(P.RIBBON)>0 end
function s.rbfilter(c) return c:IsFaceup() and c:IsCanAddCounter(P.RIBBON,1) end
function s.rbcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local max=0
 for tc in Duel.GetMatchingGroup(s.rbfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil):Iter() do
  for n=3,1,-1 do
   if tc:IsCanAddCounter(P.RIBBON,n) then max=max+n;break end
  end
  if max>=3 then break end
 end
 local opts=P.CountCost(e,tp,math.min(3,max))
 if chk==0 then return #opts>0 end
 P.Pay(e,tp,opts)
end
function s.rbop(e,tp)
 local n=e:GetLabel()
 for i=1,n do
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
  local tc=Duel.SelectMatchingCard(tp,s.rbfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil):GetFirst()
  if not tc then break end
  tc:AddCounter(P.RIBBON,1)
 end
end
