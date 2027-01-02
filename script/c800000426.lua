--Fancy Back-up!
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DRAW)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCondition(function(e,tp) return s.count(tp)>0 end)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 aux.GlobalCheck(s,function()
  local ge=Effect.CreateEffect(c)
  ge:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
  ge:SetCode(EVENT_DESTROYED)
  ge:SetOperation(s.track)
  Duel.RegisterEffect(ge,0)
 end)
end
s.listed_series={0x9008}
function s.count(tp) return Duel.GetFlagEffectLabel(tp,id) or 0 end
function s.track(e,tp,eg)
 for p=0,1 do
  local n=eg:FilterCount(function(c) return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(p) and c:IsPreviousSetCard(0x9008) and c:IsReason(REASON_BATTLE|REASON_EFFECT) end,nil)
  if n>0 then
   if Duel.GetFlagEffect(p,id)==0 then
    Duel.RegisterFlagEffect(p,id,RESET_PHASE|PHASE_END,0,1,n)
   else Duel.SetFlagEffectLabel(p,id,s.count(p)+n) end
  end
 end
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local n=s.count(tp)
 if chk==0 then return n>0 and Duel.IsPlayerCanDraw(tp,n) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,n)
end
function s.op(e,tp)
 local n=s.count(tp)
 if n>0 then Duel.Draw(tp,n,REASON_EFFECT) end
end
